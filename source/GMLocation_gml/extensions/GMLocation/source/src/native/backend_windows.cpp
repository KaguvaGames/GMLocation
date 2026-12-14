// Windows backend: Windows.Devices.Geolocation (positions, permission) and Windows.Devices.Sensors.Compass (heading),
// through C++/WinRT. Every WinRT call runs on one worker thread of our own in the multi-threaded apartment, so the
// game's thread (whatever its COM apartment) never blocks on an async operation.
#if defined(_WIN32)
#include "native/location_core.h"

#include <windows.h>
#include <shellapi.h>

#include <winrt/Windows.Devices.Geolocation.h>
#include <winrt/Windows.Devices.Sensors.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Security.Authorization.AppCapabilityAccess.h>

#include <deque>
#include <future>

namespace loc
{
namespace
{
using namespace winrt;
using namespace winrt::Windows::Devices::Geolocation;
using namespace winrt::Windows::Devices::Sensors;
using winrt::Windows::Foundation::TimeSpan;
using winrt::Windows::Security::Authorization::AppCapabilityAccess::AppCapability;
using winrt::Windows::Security::Authorization::AppCapabilityAccess::AppCapabilityAccessStatus;

double to_unix(winrt::Windows::Foundation::DateTime t)
{
    const auto sys = winrt::clock::to_sys(t);
    return std::chrono::duration_cast<std::chrono::microseconds>(sys.time_since_epoch()).count() / 1e6;
}

const char* source_name(PositionSource s)
{
    switch (s)
    {
    case PositionSource::Satellite: return "gps";
    case PositionSource::WiFi: return "wifi";
    case PositionSource::Cellular: return "cell";
    case PositionSource::IPAddress: return "ip";
    case PositionSource::Default: return "default";
    case PositionSource::Obfuscated: return "obfuscated";
    default: return "windows";
    }
}

LocationData to_data(const Geocoordinate& c)
{
    LocationData d = failure(kOk, "");
    d.success = true;
    const auto p = c.Point().Position();
    d.latitude = p.Latitude;
    d.longitude = p.Longitude;
    d.accuracy = c.Accuracy();
    if (auto aa = c.AltitudeAccuracy())
    {
        d.has_altitude = true;
        d.altitude = p.Altitude;
        d.altitude_accuracy = aa.Value();
    }
    if (auto sp = c.Speed())
    {
        const double v = sp.Value();
        if (v == v && v >= 0)
        {
            d.has_ground_speed = true;
            d.ground_speed = v;
        }
    }
    if (auto hd = c.Heading())
    {
        const double v = hd.Value();
        if (v == v && v >= 0)
        {
            d.has_course = true;
            d.course = v;
        }
    }
    d.timestamp = to_unix(c.Timestamp());
    PositionSource src = PositionSource::Unknown;
    try
    {
        src = c.PositionSource();
    }
    catch (...)
    {
    }
    // "Default" = the default location the user typed in Settings: not a measurement
    d.is_mock = src == PositionSource::Default;
    d.provider = std::string("windows-") + source_name(src);
    return d;
}

double accuracy_metres(std::int32_t a)
{
    switch (a)
    {
    case kAccBest: return 1.0;
    case kAccHigh: return 10.0;
    case kAccBalanced: return 100.0;
    case kAccLow: return 1000.0;
    default: return 3000.0;
    }
}

class WinBackend final : public Backend
{
public:
    WinBackend() { worker_ = std::thread([this] { run(); }); }
    ~WinBackend() override
    {
        {
            std::lock_guard<std::mutex> lk(m_);
            stop_ = true;
        }
        cv_.notify_all();
        if (worker_.joinable()) worker_.detach(); // never destroyed in practice (the core lives until exit)
    }

    const char* name() const override { return "Windows.Devices.Geolocation"; }

    bool is_supported() override { return true; }

    bool services_enabled() override
    {
        return call<bool>([this] { return access() != AppCapabilityAccessStatus::DeniedBySystem; }, true);
    }

    std::int32_t permission() override
    {
        return call<std::int32_t>([this] { return map_access(access()); }, kPermNotDetermined);
    }

    bool precise() override { return true; } // Windows has no "approximate" permission

    void request_permission(bool, PermissionCallback done) override
    {
        // Completed handlers, not .get(): the worker must stay free while the player looks at a prompt
        post([this, done] {
            auto finish = [this, done](GeolocationAccessStatus st, const std::string& err) {
                post([this, done, st, err] {
                    const std::int32_t status = st == GeolocationAccessStatus::Allowed ? kPermAlways
                                                : st == GeolocationAccessStatus::Denied ? kPermDenied
                                                                                        : map_access(access());
                    const bool granted = status == kPermAlways || status == kPermWhenInUse;
                    done(permission_result(status, true, granted ? kOk : kPermissionDenied,
                                           granted ? "" : (err.empty() ? "location access is off for this app (Settings > Privacy > Location)" : err)));
                });
            };
            try
            {
                auto op = Geolocator::RequestAccessAsync();
                op.Completed([finish](const auto& o, winrt::Windows::Foundation::AsyncStatus s) {
                    try
                    {
                        if (s == winrt::Windows::Foundation::AsyncStatus::Completed) finish(o.GetResults(), "");
                        else finish(GeolocationAccessStatus::Unspecified, "RequestAccessAsync did not complete");
                    }
                    catch (...)
                    {
                        finish(GeolocationAccessStatus::Unspecified, "RequestAccessAsync failed");
                    }
                });
            }
            catch (const hresult_error& e)
            {
                finish(GeolocationAccessStatus::Unspecified, to_string(e.message()));
            }
            catch (...)
            {
                finish(GeolocationAccessStatus::Unspecified, "RequestAccessAsync failed");
            }
        });
    }

    std::int32_t open_settings() override
    {
        const auto r = reinterpret_cast<INT_PTR>(ShellExecuteW(nullptr, L"open", L"ms-settings:privacy-location", nullptr, nullptr, SW_SHOWNORMAL));
        return r > 32 ? kOk : kInternal;
    }

    void last_known(FixCallback done) override
    {
        post([this, done] {
            try
            {
                ensure_geolocator();
                // A cached position of any age, or a fresh one within 5 s
                auto op = geo_.GetGeopositionAsync(TimeSpan::max(), std::chrono::seconds(5));
                op.Completed([done](const auto& o, winrt::Windows::Foundation::AsyncStatus s) {
                    try
                    {
                        if (s == winrt::Windows::Foundation::AsyncStatus::Completed) done(to_data(o.GetResults().Coordinate()));
                        else done(failure(kUnavailable, "no known position"));
                    }
                    catch (const hresult_error& e)
                    {
                        done(failure(kUnavailable, "no known position: " + to_string(e.message())));
                    }
                    catch (...)
                    {
                        done(failure(kUnavailable, "no known position"));
                    }
                });
            }
            catch (const hresult_error& e)
            {
                done(failure(kUnavailable, "no known position: " + to_string(e.message())));
            }
            catch (...)
            {
                done(failure(kUnavailable, "no known position"));
            }
        });
    }

    void set_demand(const Demand& d) override
    {
        post([this, d] {
            try
            {
                unsubscribe();
                if (!d.active) return;
                ensure_geolocator();
                geo_.DesiredAccuracyInMeters(static_cast<std::uint32_t>(accuracy_metres(d.accuracy)));
                geo_.ReportInterval(static_cast<std::uint32_t>(std::max(0, d.interval_ms)));
                geo_.MovementThreshold(d.distance_filter);
                pos_token_ = geo_.PositionChanged([](const Geolocator&, const PositionChangedEventArgs& a) {
                    try
                    {
                        Core::instance().on_fix(to_data(a.Position().Coordinate()));
                    }
                    catch (...)
                    {
                    }
                });
                status_token_ = geo_.StatusChanged([this](const Geolocator&, const StatusChangedEventArgs& a) {
                    switch (a.Status())
                    {
                    case PositionStatus::Disabled:
                    {
                        const auto acc = access();
                        if (acc == AppCapabilityAccessStatus::DeniedBySystem)
                            Core::instance().on_error(kServicesDisabled, "location services are switched off on this device");
                        else Core::instance().on_error(kPermissionDenied, "location access is off for this app (Settings > Privacy > Location)");
                        break;
                    }
                    case PositionStatus::NotAvailable:
                        Core::instance().on_error(kUnavailable, "this device cannot find its position");
                        break;
                    case PositionStatus::NoData:
                        Core::instance().on_error(kUnavailable, "no position right now", true);
                        break;
                    default: break;
                    }
                });
                subscribed_ = true;
            }
            catch (const hresult_error& e)
            {
                Core::instance().on_error(kInternal, "Geolocator: " + to_string(e.message()));
            }
            catch (...)
            {
                Core::instance().on_error(kInternal, "Geolocator failed");
            }
        });
    }

    bool heading_supported() override
    {
        return call<bool>([this] { return compass() != nullptr; }, false);
    }

    std::int32_t start_heading(double filter_degrees) override
    {
        return call<std::int32_t>(
            [this, filter_degrees] {
                Compass c = compass();
                if (!c) return kUnsupported;
                stop_heading_now();
                try
                {
                    c.ReportInterval(std::max<std::uint32_t>(c.MinimumReportInterval(), 100));
                    try
                    {
                        c.ReportThreshold().Degrees(filter_degrees);
                    }
                    catch (...)
                    {
                    }
                    compass_token_ = c.ReadingChanged([](const Compass&, const CompassReadingChangedEventArgs& a) {
                        const auto r = a.Reading();
                        LocationHeading h{};
                        h.success = true;
                        h.magnetic_heading = r.HeadingMagneticNorth();
                        h.true_heading = r.HeadingTrueNorth() ? r.HeadingTrueNorth().Value() : -1.0;
                        switch (r.HeadingAccuracy())
                        {
                        case MagnetometerAccuracy::High: h.accuracy = 5; break;
                        case MagnetometerAccuracy::Approximate: h.accuracy = 20; break;
                        default: h.accuracy = -1; break;
                        }
                        h.timestamp = to_unix(r.Timestamp());
                        Core::instance().on_heading(h);
                    });
                    compass_on_ = true;
                    return kOk;
                }
                catch (...)
                {
                    return kInternal;
                }
            },
            kInternal);
    }

    void stop_heading() override
    {
        post([this] { stop_heading_now(); });
    }

    void shutdown() override
    {
        post([this] {
            unsubscribe();
            stop_heading_now();
        });
    }

private:
    // --- worker ---
    void run()
    {
        winrt::init_apartment(winrt::apartment_type::multi_threaded);
        std::unique_lock<std::mutex> lk(m_);
        for (;;)
        {
            cv_.wait(lk, [this] { return stop_ || !jobs_.empty(); });
            if (stop_) break;
            auto job = std::move(jobs_.front());
            jobs_.pop_front();
            lk.unlock();
            try
            {
                job();
            }
            catch (...)
            {
            }
            lk.lock();
        }
    }

    void post(std::function<void()> job)
    {
        {
            std::lock_guard<std::mutex> lk(m_);
            jobs_.push_back(std::move(job));
        }
        cv_.notify_one();
    }

    template <class T, class F> T call(F f, T fallback)
    {
        if (std::this_thread::get_id() == worker_.get_id()) return f();
        auto p = std::make_shared<std::promise<T>>();
        auto fut = p->get_future();
        post([p, f]() mutable {
            try
            {
                p->set_value(f());
            }
            catch (...)
            {
                p->set_exception(std::current_exception());
            }
        });
        try
        {
            if (fut.wait_for(std::chrono::seconds(10)) != std::future_status::ready) return fallback;
            return fut.get();
        }
        catch (...)
        {
            return fallback;
        }
    }

    // --- worker-thread helpers ---
    AppCapabilityAccessStatus access()
    {
        try
        {
            if (!cap_) cap_ = AppCapability::Create(L"location");
            return cap_.CheckAccess();
        }
        catch (...)
        {
            return AppCapabilityAccessStatus::UserPromptRequired;
        }
    }

    static std::int32_t map_access(AppCapabilityAccessStatus s)
    {
        switch (s)
        {
        case AppCapabilityAccessStatus::Allowed: return kPermAlways; // desktop apps are never limited to the foreground
        case AppCapabilityAccessStatus::UserPromptRequired: return kPermNotDetermined;
        case AppCapabilityAccessStatus::DeniedBySystem: return kPermDenied;
        case AppCapabilityAccessStatus::NotDeclaredByApp: return kPermDenied;
        default: return kPermDenied; // DeniedByUser
        }
    }

    void ensure_geolocator()
    {
        if (!geo_) geo_ = Geolocator();
    }

    void unsubscribe()
    {
        if (geo_ && subscribed_)
        {
            geo_.PositionChanged(pos_token_);
            geo_.StatusChanged(status_token_);
        }
        subscribed_ = false;
    }

    Compass compass()
    {
        if (!compass_checked_)
        {
            compass_checked_ = true;
            try
            {
                compass_ = Compass::GetDefault();
            }
            catch (...)
            {
                compass_ = nullptr;
            }
        }
        return compass_;
    }

    void stop_heading_now()
    {
        if (compass_ && compass_on_)
        {
            compass_.ReadingChanged(compass_token_);
            compass_.ReportInterval(0);
        }
        compass_on_ = false;
    }

    std::thread worker_;
    std::mutex m_;
    std::condition_variable cv_;
    std::deque<std::function<void()>> jobs_;
    bool stop_ = false;

    // worker thread only
    AppCapability cap_{nullptr};
    Geolocator geo_{nullptr};
    winrt::event_token pos_token_{}, status_token_{};
    bool subscribed_ = false;
    Compass compass_{nullptr};
    bool compass_checked_ = false;
    bool compass_on_ = false;
    winrt::event_token compass_token_{};
};
} // namespace

std::unique_ptr<Backend> make_backend() { return std::make_unique<WinBackend>(); }
} // namespace loc
#endif
