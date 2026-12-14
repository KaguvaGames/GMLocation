#include "native/location_core.h"

#include <algorithm>
#include <cmath>

namespace loc
{
namespace
{
constexpr double kPi = 3.14159265358979323846;
constexpr double kDeg = kPi / 180.0;
constexpr const char* kVersion = "1.0.0";

double clamp_lat(double v) { return std::max(-90.0, std::min(90.0, v)); }

double wrap360(double v)
{
    v = std::fmod(v, 360.0);
    if (v < 0) v += 360.0;
    return v;
}

double wrap180(double v)
{
    v = std::fmod(v + 180.0, 360.0);
    if (v < 0) v += 360.0;
    return v - 180.0;
}

bool valid_coords(double lat, double lon)
{
    return std::isfinite(lat) && std::isfinite(lon) && lat >= -90.0 && lat <= 90.0 && lon >= -180.0 && lon <= 180.0;
}

// Simulation mode: the real service is left alone; positions and headings come only from location_simulate*
class SimBackend final : public Backend
{
public:
    const char* name() const override { return "simulation"; }
    bool is_supported() override { return true; }
    bool services_enabled() override { return true; }
    std::int32_t permission() override { return kPermWhenInUse; }
    bool precise() override { return true; }
    void request_permission(bool, PermissionCallback done) override { done(permission_result(kPermWhenInUse, true, kOk, "")); }
    std::int32_t open_settings() override { return kOk; }
    void last_known(FixCallback done) override
    {
        LocationData d = Core::instance().latest();
        done(d);
    }
    void set_demand(const Demand&) override {}
    bool heading_supported() override { return true; }
    std::int32_t start_heading(double) override { return kOk; }
    void stop_heading() override {}
    void shutdown() override {}
};

SimBackend& sim_backend()
{
    static SimBackend s;
    return s;
}
} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------------------------------------------------

double now_unix()
{
    using namespace std::chrono;
    return duration_cast<microseconds>(system_clock::now().time_since_epoch()).count() / 1e6;
}

LocationData failure(std::int32_t error, const std::string& message)
{
    LocationData d{};
    d.success = false;
    d.error = error;
    d.message = message;
    d.accuracy = -1;
    d.altitude_accuracy = -1;
    d.ground_speed_accuracy = -1;
    d.course_accuracy = -1;
    d.timestamp = now_unix();
    return d;
}

LocationPermissionResult permission_result(std::int32_t status, bool precise, std::int32_t error, const std::string& message)
{
    LocationPermissionResult r{};
    r.status = status;
    r.granted = status == kPermWhenInUse || status == kPermAlways;
    r.precise = r.granted && precise;
    r.error = error;
    r.message = message;
    return r;
}

const char* error_name(std::int32_t error)
{
    switch (error)
    {
    case kOk: return "Ok";
    case kInvalidArgument: return "InvalidArgument";
    case kInvalidHandle: return "InvalidHandle";
    case kPermissionDenied: return "PermissionDenied";
    case kServicesDisabled: return "ServicesDisabled";
    case kUnsupported: return "Unsupported";
    case kTimeout: return "Timeout";
    case kBusy: return "Busy";
    case kUnavailable: return "Unavailable";
    case -9: return "NoActivity";
    case kCancelled: return "Cancelled";
    default: return "Internal";
    }
}

double distance(double lat1, double lon1, double lat2, double lon2)
{
    const double p1 = lat1 * kDeg, p2 = lat2 * kDeg;
    const double dp = (lat2 - lat1) * kDeg, dl = (lon2 - lon1) * kDeg;
    const double a = std::sin(dp / 2) * std::sin(dp / 2) + std::cos(p1) * std::cos(p2) * std::sin(dl / 2) * std::sin(dl / 2);
    return 2.0 * kEarthRadius * std::atan2(std::sqrt(a), std::sqrt(std::max(0.0, 1.0 - a)));
}

double bearing(double lat1, double lon1, double lat2, double lon2)
{
    const double p1 = lat1 * kDeg, p2 = lat2 * kDeg, dl = (lon2 - lon1) * kDeg;
    const double y = std::sin(dl) * std::cos(p2);
    const double x = std::cos(p1) * std::sin(p2) - std::sin(p1) * std::cos(p2) * std::cos(dl);
    if (x == 0.0 && y == 0.0) return 0.0;
    return wrap360(std::atan2(y, x) / kDeg);
}

LocationPoint destination(double lat, double lon, double bearing_deg, double distance_m)
{
    const double d = distance_m / kEarthRadius, b = bearing_deg * kDeg;
    const double p1 = lat * kDeg, l1 = lon * kDeg;
    const double sp2 = std::sin(p1) * std::cos(d) + std::cos(p1) * std::sin(d) * std::cos(b);
    const double p2 = std::asin(std::max(-1.0, std::min(1.0, sp2)));
    const double l2 = l1 + std::atan2(std::sin(b) * std::sin(d) * std::cos(p1), std::cos(d) - std::sin(p1) * sp2);
    LocationPoint p{};
    p.latitude = clamp_lat(p2 / kDeg);
    p.longitude = wrap180(l2 / kDeg);
    return p;
}

// ---------------------------------------------------------------------------------------------------------------------
// Core
// ---------------------------------------------------------------------------------------------------------------------

Core& Core::instance()
{
    // Never destroyed: at process exit a joinable timer thread would terminate the game, and joining it while the
    // library unloads can deadlock. location_shutdown (the extension's final function) stops everything first.
    static Core* core = new Core();
    return *core;
}

void Core::ensure_backend_locked()
{
    if (!backend_) backend_ = make_backend();
}

Backend& Core::backend()
{
    std::lock_guard<std::mutex> lk(m_);
    ensure_backend_locked();
    if (sim_) return sim_backend();
    return *backend_;
}

std::string Core::version()
{
    return std::string("GMLocation ") + kVersion + " (" + backend().name() + ")";
}

std::string Core::last_error()
{
    std::lock_guard<std::mutex> lk(m_);
    return last_error_;
}

void Core::set_error(const std::string& message)
{
    std::lock_guard<std::mutex> lk(m_);
    last_error_ = message;
}

Demand Core::demand_locked() const
{
    Demand d;
    if (updating_)
    {
        d.active = true;
        d.accuracy = updates_opts_.accuracy ? static_cast<std::int32_t>(*updates_opts_.accuracy) : kAccHigh;
        if (d.accuracy < kAccBest || d.accuracy > kAccPassive) d.accuracy = kAccHigh;
        d.interval_ms = updates_opts_.interval_ms ? std::max(0, *updates_opts_.interval_ms) : 1000;
        d.distance_filter = updates_opts_.distance_filter ? std::max(0.0, *updates_opts_.distance_filter) : 0.0;
        d.background = updates_opts_.background.value_or(false);
    }
    for (const auto& s : singles_)
    {
        if (!d.active)
        {
            d.active = true;
            d.accuracy = s.accuracy;
            d.interval_ms = 1000;
            d.distance_filter = 0.0;
        }
        else
        {
            d.accuracy = std::min(d.accuracy, s.accuracy); // lower = more accurate (Passive is last)
            d.interval_ms = std::min(d.interval_ms, 1000);
            d.distance_filter = 0.0;
        }
    }
    return d;
}

void Core::apply_demand()
{
    std::lock_guard<std::mutex> dl(demand_m_);
    Demand d;
    Backend* b;
    {
        std::lock_guard<std::mutex> lk(m_);
        ensure_backend_locked();
        d = sim_ ? Demand{} : demand_locked();
        b = backend_.get();
        if (d.active == applied_.active && d.accuracy == applied_.accuracy && d.interval_ms == applied_.interval_ms &&
            d.distance_filter == applied_.distance_filter && d.background == applied_.background)
            return;
        applied_ = d;
    }
    b->set_demand(d);
}

void Core::shutdown()
{
    std::vector<GMFunction> cancel_fix;
    GMFunction cancel_perm;
    Backend* b = nullptr;
    {
        std::lock_guard<std::mutex> lk(m_);
        for (auto& s : singles_) cancel_fix.push_back(std::move(s.callback));
        singles_.clear();
        updating_ = false;
        updates_cb_ = nullptr;
        heading_on_ = false;
        heading_cb_ = nullptr;
        fences_.clear();
        if (permission_pending_) cancel_perm = std::move(permission_cb_);
        permission_cb_ = nullptr;
        permission_pending_ = false;
        ++permission_token_;
        timer_stop_ = true;
        sim_ = false;
        applied_ = Demand{};
        b = backend_.get();
    }
    timer_cv_.notify_all();
    if (timer_.joinable() && timer_.get_id() != std::this_thread::get_id()) timer_.join();
    {
        std::lock_guard<std::mutex> lk(m_);
        timer_stop_ = false;
    }
    if (b)
    {
        b->stop_heading();
        b->shutdown();
    }
    for (auto& cb : cancel_fix) cb.call(failure(kCancelled, "location_shutdown was called"));
    if (cancel_perm) cancel_perm.call(permission_result(kPermNotDetermined, false, kCancelled, "location_shutdown was called"));
}

// --- permission -------------------------------------------------------------------------------------------------------

std::int32_t Core::request_permission(bool always, const GMFunction& callback)
{
    std::uint64_t token;
    {
        std::lock_guard<std::mutex> lk(m_);
        if (permission_pending_)
        {
            last_error_ = "location_request_permission: a request is already waiting for the player";
            LocationPermissionResult r = permission_result(kPermNotDetermined, false, kBusy, last_error_);
            callback.call(r);
            return kBusy;
        }
        permission_pending_ = true;
        permission_cb_ = callback;
        token = ++permission_token_;
    }
    backend().request_permission(always, [this, token](const LocationPermissionResult& result) {
        GMFunction cb;
        {
            std::lock_guard<std::mutex> lk(m_);
            if (!permission_pending_ || token != permission_token_) return; // cancelled by shutdown
            permission_pending_ = false;
            cb = std::move(permission_cb_);
            permission_cb_ = nullptr;
            if (result.error != kOk) last_error_ = result.message;
        }
        cb.call(result);
    });
    return kOk;
}

// --- positions --------------------------------------------------------------------------------------------------------

namespace
{
// Ok when positions can be measured now, else the reason (and its message)
std::int32_t can_locate(Backend& b, std::string& why)
{
    if (!b.is_supported())
    {
        why = "no location service on this platform";
        return kUnsupported;
    }
    if (!b.services_enabled())
    {
        why = "location services are switched off on this device";
        return kServicesDisabled;
    }
    const std::int32_t p = b.permission();
    if (p == kPermWhenInUse || p == kPermAlways) return kOk;
    why = p == kPermNotDetermined ? "no location permission yet: call location_request_permission first"
          : p == kPermRestricted   ? "location access is restricted on this device"
                                   : "the player has not allowed location access";
    return kPermissionDenied;
}
} // namespace

std::int32_t Core::get_last_known(const GMFunction& callback)
{
    Backend& b = backend();
    std::string why;
    const std::int32_t err = can_locate(b, why);
    if (err != kOk)
    {
        set_error("location_get_last_known: " + why);
        callback.call(failure(err, why));
        return err;
    }
    GMFunction cb = callback;
    b.last_known([cb](const LocationData& d) { cb.call(d); });
    return kOk;
}

std::int32_t Core::get_current(const std::optional<LocationOptions>& options, const GMFunction& callback)
{
    Backend& b = backend();
    std::string why;
    const std::int32_t err = can_locate(b, why);
    if (err != kOk)
    {
        set_error("location_get_current: " + why);
        callback.call(failure(err, why));
        return err;
    }
    const std::int32_t timeout = options && options->timeout_ms && *options->timeout_ms > 0 ? *options->timeout_ms : 30000;
    const std::int32_t max_age = options && options->max_age_ms ? std::max(0, *options->max_age_ms) : 0;
    std::int32_t accuracy = options && options->accuracy ? static_cast<std::int32_t>(*options->accuracy) : kAccHigh;
    if (accuracy < kAccBest || accuracy > kAccPassive) accuracy = kAccHigh; // unknown values mean High (as on Android)
    {
        std::lock_guard<std::mutex> lk(m_);
        if (max_age > 0 && latest_ && (now_unix() - latest_->timestamp) * 1000.0 <= max_age)
        {
            LocationData d = *latest_;
            callback.call(d);
            return kOk;
        }
        Single s{next_single_++, callback, std::chrono::steady_clock::now() + std::chrono::milliseconds(timeout), accuracy};
        singles_.push_back(std::move(s));
        start_timer_locked();
    }
    timer_cv_.notify_all();
    apply_demand();
    return kOk;
}

std::int32_t Core::start_updates(const std::optional<LocationOptions>& options, const GMFunction& callback)
{
    Backend& b = backend();
    std::string why;
    const std::int32_t err = can_locate(b, why);
    if (err != kOk)
    {
        set_error("location_start_updates: " + why);
        callback.call(failure(err, why));
        return err;
    }
    GMFunction old;
    {
        std::lock_guard<std::mutex> lk(m_);
        old = std::move(updates_cb_);
        updates_cb_ = callback;
        updates_opts_ = options.value_or(LocationOptions{});
        updating_ = true;
    }
    old = nullptr; // released outside the lock
    apply_demand();
    return kOk;
}

std::int32_t Core::stop_updates()
{
    GMFunction old;
    {
        std::lock_guard<std::mutex> lk(m_);
        updating_ = false;
        old = std::move(updates_cb_);
        updates_cb_ = nullptr;
    }
    old = nullptr;
    apply_demand();
    return kOk;
}

bool Core::is_updating()
{
    std::lock_guard<std::mutex> lk(m_);
    return updating_;
}

LocationData Core::latest()
{
    std::lock_guard<std::mutex> lk(m_);
    if (latest_) return *latest_;
    return failure(kUnavailable, "no position received yet");
}

std::int32_t Core::simulate(const LocationData& data)
{
    if (!valid_coords(data.latitude, data.longitude))
    {
        set_error("location_simulate: latitude must be -90..90 and longitude -180..180");
        return kInvalidArgument;
    }
    LocationData d = data;
    d.success = true;
    d.error = kOk;
    d.is_mock = true;
    if (!(d.timestamp > 0)) d.timestamp = now_unix();
    if (d.provider.empty()) d.provider = "simulated";
    on_fix(d);
    return kOk;
}

std::int32_t Core::set_simulation(bool enabled)
{
    {
        std::lock_guard<std::mutex> lk(m_);
        ensure_backend_locked();
        if (sim_ == enabled) return kOk;
        sim_ = enabled;
    }
    // the real backend starts / stops; its heading too
    apply_demand();
    Backend* real;
    bool heading;
    double filter;
    {
        std::lock_guard<std::mutex> lk(m_);
        real = backend_.get();
        heading = heading_on_;
        filter = heading_filter_;
    }
    if (heading)
    {
        if (enabled) real->stop_heading();
        else if (real->heading_supported()) real->start_heading(filter);
    }
    return kOk;
}

bool Core::is_simulation()
{
    std::lock_guard<std::mutex> lk(m_);
    return sim_;
}

std::int32_t Core::simulate_heading(double magnetic, double true_heading)
{
    if (!std::isfinite(magnetic))
    {
        set_error("location_simulate_heading: heading must be a number");
        return kInvalidArgument;
    }
    LocationHeading h{};
    h.success = true;
    h.error = kOk;
    h.magnetic_heading = wrap360(magnetic);
    h.true_heading = std::isfinite(true_heading) && true_heading >= 0 ? wrap360(true_heading) : -1.0;
    h.accuracy = 0;
    h.timestamp = now_unix();
    {
        std::lock_guard<std::mutex> lk(m_);
        last_heading_ = -1000.0; // a simulated heading always goes through the filter
    }
    on_heading(h);
    return kOk;
}

// --- heading ----------------------------------------------------------------------------------------------------------

std::int32_t Core::start_heading(double filter_degrees, const GMFunction& callback)
{
    if (!std::isfinite(filter_degrees) || filter_degrees < 0)
    {
        set_error("location_start_heading: filter_degrees must be 0 or more");
        LocationHeading h{};
        h.error = kInvalidArgument;
        h.message = "filter_degrees must be 0 or more";
        h.true_heading = h.accuracy = -1;
        h.timestamp = now_unix();
        callback.call(h);
        return kInvalidArgument;
    }
    Backend& b = backend();
    if (!b.heading_supported())
    {
        set_error("location_start_heading: this device has no compass");
        LocationHeading h{};
        h.error = kUnsupported;
        h.message = "this device has no compass";
        h.true_heading = h.accuracy = -1;
        h.timestamp = now_unix();
        callback.call(h);
        return kUnsupported;
    }
    GMFunction old;
    {
        std::lock_guard<std::mutex> lk(m_);
        old = std::move(heading_cb_);
        heading_cb_ = callback;
        heading_on_ = true;
        heading_filter_ = filter_degrees;
        last_heading_ = -1000.0;
    }
    old = nullptr;
    const std::int32_t err = b.start_heading(filter_degrees);
    if (err != kOk)
    {
        GMFunction cb;
        {
            std::lock_guard<std::mutex> lk(m_);
            heading_on_ = false;
            cb = std::move(heading_cb_);
            heading_cb_ = nullptr;
        }
        set_error(std::string("location_start_heading: ") + error_name(err));
        LocationHeading h{};
        h.error = err;
        h.message = "the compass could not be started";
        h.true_heading = h.accuracy = -1;
        h.timestamp = now_unix();
        cb.call(h);
        return err;
    }
    return kOk;
}

std::int32_t Core::stop_heading()
{
    GMFunction old;
    {
        std::lock_guard<std::mutex> lk(m_);
        if (!heading_on_) return kOk;
        heading_on_ = false;
        old = std::move(heading_cb_);
        heading_cb_ = nullptr;
    }
    old = nullptr;
    backend().stop_heading();
    return kOk;
}

void Core::on_heading(const LocationHeading& heading)
{
    GMFunction cb;
    {
        std::lock_guard<std::mutex> lk(m_);
        if (!heading_on_) return;
        if (heading.success && last_heading_ > -999.0)
        {
            const double delta = std::fabs(wrap180(heading.magnetic_heading - last_heading_));
            if (delta < heading_filter_) return;
        }
        if (heading.success) last_heading_ = heading.magnetic_heading;
        cb = heading_cb_;
    }
    cb.call(heading);
}

// --- geofences --------------------------------------------------------------------------------------------------------

std::int32_t Core::geofence_add(double lat, double lon, double radius, const std::string& name, const GMFunction& callback)
{
    if (!valid_coords(lat, lon) || !std::isfinite(radius) || radius <= 0)
    {
        set_error("location_geofence_add: latitude must be -90..90, longitude -180..180 and radius > 0");
        return kInvalidArgument;
    }
    std::lock_guard<std::mutex> lk(m_);
    if (next_fence_ >= 0x7FFFFFFF) next_fence_ = 1;
    const std::int32_t id = next_fence_++;
    Geofence g{lat, lon, radius, name, callback, 0};
    fences_.emplace(id, std::move(g));
    return id;
}

std::int32_t Core::geofence_remove(std::int32_t id)
{
    GMFunction old;
    {
        std::lock_guard<std::mutex> lk(m_);
        auto it = fences_.find(id);
        if (it == fences_.end())
        {
            last_error_ = "location_geofence_remove: no geofence " + std::to_string(id);
            return kInvalidHandle;
        }
        old = std::move(it->second.callback);
        fences_.erase(it);
    }
    return kOk;
}

std::int32_t Core::geofence_clear()
{
    std::map<std::int32_t, Geofence> old;
    {
        std::lock_guard<std::mutex> lk(m_);
        old.swap(fences_);
    }
    return kOk;
}

std::int32_t Core::geofence_count()
{
    std::lock_guard<std::mutex> lk(m_);
    return static_cast<std::int32_t>(fences_.size());
}

std::int32_t Core::geofence_state(std::int32_t id)
{
    std::lock_guard<std::mutex> lk(m_);
    auto it = fences_.find(id);
    if (it == fences_.end())
    {
        last_error_ = "location_geofence_get_state: no geofence " + std::to_string(id);
        return kInvalidHandle;
    }
    return it->second.state;
}

// --- incoming ---------------------------------------------------------------------------------------------------------

void Core::on_fix(LocationData fix)
{
    if (!(fix.timestamp > 0)) fix.timestamp = now_unix();
    fix.success = true;
    fix.error = kOk;
    GMFunction ucb;
    std::vector<GMFunction> singles;
    std::vector<std::pair<GMFunction, LocationGeofenceEvent>> events;
    {
        std::lock_guard<std::mutex> lk(m_);
        if (!latest_ || fix.timestamp >= latest_->timestamp) latest_ = fix;
        if (updating_) ucb = updates_cb_;
        // single requests take a fresh position (an old cached one first delivered by some services is skipped)
        const double age = now_unix() - fix.timestamp;
        for (auto it = singles_.begin(); it != singles_.end();)
        {
            if (age <= 15.0 || fix.is_mock)
            {
                singles.push_back(std::move(it->callback));
                it = singles_.erase(it);
            }
            else ++it;
        }
        for (auto& [id, g] : fences_)
        {
            const double d = distance(fix.latitude, fix.longitude, g.lat, g.lon);
            const std::int32_t now_state = d <= g.radius ? 1 : 2;
            if (now_state == g.state) continue;
            const bool first = g.state == 0;
            g.state = now_state;
            if (first && now_state == 2) continue; // starting outside is not an Exit
            LocationGeofenceEvent e{};
            e.geofence = id;
            e.name = g.name;
            e.transition = now_state == 1 ? 1 : 2;
            e.latitude = fix.latitude;
            e.longitude = fix.longitude;
            e.distance = d;
            e.timestamp = fix.timestamp;
            events.emplace_back(g.callback, std::move(e));
        }
    }
    if (ucb) ucb.call(fix);
    for (auto& cb : singles) cb.call(fix);
    for (auto& [cb, e] : events) cb.call(e);
    if (!singles.empty()) apply_demand();
}

void Core::on_error(std::int32_t error, const std::string& message, bool transient)
{
    GMFunction ucb;
    std::vector<GMFunction> singles;
    {
        std::lock_guard<std::mutex> lk(m_);
        if (sim_) return; // the real service's troubles don't reach a simulation
        last_error_ = message;
        if (updating_) ucb = updates_cb_;
        if (!transient)
        {
            for (auto& s : singles_) singles.push_back(std::move(s.callback));
            singles_.clear();
        }
    }
    const LocationData f = failure(error, message);
    if (ucb) ucb.call(f);
    for (auto& cb : singles) cb.call(f);
    if (!singles.empty()) apply_demand();
}

// --- single-request timeouts ------------------------------------------------------------------------------------------

void Core::start_timer_locked()
{
    if (timer_.joinable()) return;
    timer_ = std::thread([this] { timer_main(); });
}

void Core::timer_main()
{
    std::unique_lock<std::mutex> lk(m_);
    while (!timer_stop_)
    {
        if (singles_.empty())
        {
            timer_cv_.wait(lk);
            continue;
        }
        auto next = singles_.front().deadline;
        for (const auto& s : singles_) next = std::min(next, s.deadline);
        if (timer_cv_.wait_until(lk, next) != std::cv_status::timeout && std::chrono::steady_clock::now() < next) continue;
        if (timer_stop_) break;
        const auto now = std::chrono::steady_clock::now();
        std::vector<GMFunction> expired;
        for (auto it = singles_.begin(); it != singles_.end();)
        {
            if (it->deadline <= now)
            {
                expired.push_back(std::move(it->callback));
                it = singles_.erase(it);
            }
            else ++it;
        }
        if (expired.empty()) continue;
        last_error_ = "location_get_current: no position in time";
        lk.unlock();
        for (auto& cb : expired) cb.call(failure(kTimeout, "no position in time"));
        expired.clear();
        apply_demand();
        lk.lock();
    }
}

} // namespace loc
