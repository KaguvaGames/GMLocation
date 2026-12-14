// GMLocation core: everything that is the same on Windows, macOS, iOS and Linux (state, callbacks, geofences,
// timeouts, maths). A platform Backend (location_backend.h) only measures positions and handles permission.
// Android has its own Java implementation of the same behaviour (AndroidSource/Java/GMLocation.java), and HTML5 a
// JavaScript one (GMLocation.js): keep the three in step.
#pragma once

#include "native/GMLocationInternal_native.h"

#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <thread>
#include <vector>

namespace loc
{
using gm::wire::GMFunction;
using gm_structs::LocationData;
using gm_structs::LocationGeofenceEvent;
using gm_structs::LocationHeading;
using gm_structs::LocationOptions;
using gm_structs::LocationPermissionResult;
using gm_structs::LocationPoint;

constexpr std::int32_t kOk = 0;
constexpr std::int32_t kInvalidArgument = -1;
constexpr std::int32_t kInvalidHandle = -2;
constexpr std::int32_t kPermissionDenied = -3;
constexpr std::int32_t kServicesDisabled = -4;
constexpr std::int32_t kUnsupported = -5;
constexpr std::int32_t kTimeout = -6;
constexpr std::int32_t kBusy = -7;
constexpr std::int32_t kUnavailable = -8;
constexpr std::int32_t kCancelled = -10;
constexpr std::int32_t kInternal = -11;

constexpr std::int32_t kPermNotDetermined = 0;
constexpr std::int32_t kPermDenied = 1;
constexpr std::int32_t kPermRestricted = 2;
constexpr std::int32_t kPermWhenInUse = 3;
constexpr std::int32_t kPermAlways = 4;

constexpr std::int32_t kAccBest = 0;
constexpr std::int32_t kAccHigh = 1;
constexpr std::int32_t kAccBalanced = 2;
constexpr std::int32_t kAccLow = 3;
constexpr std::int32_t kAccPassive = 4;

// What the backend is asked to deliver (the most demanding of updates + waiting single requests)
struct Demand
{
    bool active = false;
    std::int32_t accuracy = kAccHigh;
    std::int32_t interval_ms = 1000;
    double distance_filter = 0.0;
    bool background = false;
};

using PermissionCallback = std::function<void(const LocationPermissionResult&)>;
using FixCallback = std::function<void(const LocationData&)>;

// A platform's location service. Every method is called from the game thread (or the core's timer thread for
// set_demand) without the core's lock held. Results go back through Core::instance().on_fix / on_error / on_heading.
class Backend
{
public:
    virtual ~Backend() = default;
    virtual const char* name() const = 0;
    virtual bool is_supported() = 0;
    virtual bool services_enabled() = 0;
    virtual std::int32_t permission() = 0;
    virtual bool precise() = 0;
    // Must call done exactly once (any thread)
    virtual void request_permission(bool always, PermissionCallback done) = 0;
    virtual std::int32_t open_settings() = 0;
    // Must call done exactly once (any thread): success = false + Unavailable when there is none
    virtual void last_known(FixCallback done) = 0;
    // Start / change / stop position updates (demand.active = false stops)
    virtual void set_demand(const Demand& demand) = 0;
    virtual bool heading_supported() = 0;
    // Returns Ok or a LocationError
    virtual std::int32_t start_heading(double filter_degrees) = 0;
    virtual void stop_heading() = 0;
    virtual void shutdown() = 0;
};

std::unique_ptr<Backend> make_backend();

// Helpers shared by the backends
double now_unix();
LocationData failure(std::int32_t error, const std::string& message);
LocationPermissionResult permission_result(std::int32_t status, bool precise, std::int32_t error, const std::string& message);
const char* error_name(std::int32_t error);

// Maths (sphere of the Earth's mean radius)
constexpr double kEarthRadius = 6371008.8;
double distance(double lat1, double lon1, double lat2, double lon2);
double bearing(double lat1, double lon1, double lat2, double lon2);
LocationPoint destination(double lat, double lon, double bearing_deg, double distance_m);

class Core
{
public:
    static Core& instance();

    // --- API (game thread) ---
    std::string version();
    std::string last_error();
    void set_error(const std::string& message);
    void shutdown();
    Backend& backend();

    std::int32_t request_permission(bool always, const GMFunction& callback);
    std::int32_t get_last_known(const GMFunction& callback);
    std::int32_t get_current(const std::optional<LocationOptions>& options, const GMFunction& callback);
    std::int32_t start_updates(const std::optional<LocationOptions>& options, const GMFunction& callback);
    std::int32_t stop_updates();
    bool is_updating();
    LocationData latest();
    std::int32_t simulate(const LocationData& data);
    std::int32_t set_simulation(bool enabled);
    bool is_simulation();
    std::int32_t simulate_heading(double magnetic, double true_heading);

    std::int32_t start_heading(double filter_degrees, const GMFunction& callback);
    std::int32_t stop_heading();

    std::int32_t geofence_add(double lat, double lon, double radius, const std::string& name, const GMFunction& callback);
    std::int32_t geofence_remove(std::int32_t id);
    std::int32_t geofence_clear();
    std::int32_t geofence_count();
    std::int32_t geofence_state(std::int32_t id);

    // --- from backends (any thread) ---
    void on_fix(LocationData fix);
    // A failure that ends waiting single requests and is reported to the updates callback (permission revoked,
    // services switched off). transient = true: only reported to the updates callback
    void on_error(std::int32_t error, const std::string& message, bool transient = false);
    void on_heading(const LocationHeading& heading);

private:
    Core() = default;
    struct Single
    {
        std::uint64_t id;
        GMFunction callback;
        std::chrono::steady_clock::time_point deadline;
        std::int32_t accuracy;
    };
    struct Geofence
    {
        double lat, lon, radius;
        std::string name;
        GMFunction callback;
        std::int32_t state = 0; // LocationGeofenceState
    };

    void ensure_backend_locked();
    Demand demand_locked() const;
    void apply_demand(); // locks
    void start_timer_locked();
    void timer_main();

    std::mutex m_;
    std::mutex demand_m_; // serialises Backend::set_demand calls
    bool sim_ = false;
    GMFunction permission_cb_;
    std::unique_ptr<Backend> backend_;
    std::string last_error_;

    bool updating_ = false;
    GMFunction updates_cb_;
    LocationOptions updates_opts_{};

    std::vector<Single> singles_;
    std::uint64_t next_single_ = 1;

    bool heading_on_ = false;
    GMFunction heading_cb_;
    double heading_filter_ = 0.0;
    double last_heading_ = -1000.0;

    std::map<std::int32_t, Geofence> fences_;
    std::int32_t next_fence_ = 1;

    std::optional<LocationData> latest_;

    bool permission_pending_ = false;
    std::uint64_t permission_token_ = 0;

    std::thread timer_;
    std::condition_variable timer_cv_;
    bool timer_stop_ = false;
    Demand applied_{};
};

} // namespace loc
