// GMLocation entry points (Windows, macOS, iOS, Linux): the generated interface, forwarded to the shared core.
#include "GMLocation_native.h"
#include "native/location_core.h"

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;
using loc::Core;

std::string location_get_version() { return Core::instance().version(); }
std::string location_last_error() { return Core::instance().last_error(); }
void location_shutdown() { Core::instance().shutdown(); }
bool location_is_supported() { return Core::instance().backend().is_supported(); }
bool location_services_enabled() { return Core::instance().backend().services_enabled(); }
std::int32_t location_get_permission() { return Core::instance().backend().permission(); }
bool location_is_precise()
{
    loc::Backend& b = Core::instance().backend();
    const std::int32_t p = b.permission();
    return (p == loc::kPermWhenInUse || p == loc::kPermAlways) && b.precise();
}

std::int32_t location_request_permission(bool always, const GMFunction& callback)
{
    return Core::instance().request_permission(always, callback);
}

std::int32_t location_open_settings()
{
    const std::int32_t r = Core::instance().backend().open_settings();
    if (r != loc::kOk) Core::instance().set_error(std::string("location_open_settings: ") + loc::error_name(r));
    return r;
}

std::int32_t location_get_last_known(const GMFunction& callback) { return Core::instance().get_last_known(callback); }

std::int32_t location_get_current(const std::optional<LocationOptions>& options, const GMFunction& callback)
{
    return Core::instance().get_current(options, callback);
}

std::int32_t location_start_updates(const std::optional<LocationOptions>& options, const GMFunction& callback)
{
    return Core::instance().start_updates(options, callback);
}

std::int32_t location_stop_updates() { return Core::instance().stop_updates(); }
bool location_is_updating() { return Core::instance().is_updating(); }
LocationData location_get_latest() { return Core::instance().latest(); }
std::int32_t location_simulate(const LocationData& data) { return Core::instance().simulate(data); }
std::int32_t location_set_simulation(bool enabled) { return Core::instance().set_simulation(enabled); }
bool location_is_simulation() { return Core::instance().is_simulation(); }
std::int32_t location_simulate_heading(double magnetic_heading, double true_heading)
{
    return Core::instance().simulate_heading(magnetic_heading, true_heading);
}

bool location_heading_is_supported() { return Core::instance().backend().heading_supported(); }
std::int32_t location_start_heading(double filter_degrees, const GMFunction& callback)
{
    return Core::instance().start_heading(filter_degrees, callback);
}
std::int32_t location_stop_heading() { return Core::instance().stop_heading(); }

std::int32_t location_geofence_add(double latitude, double longitude, double radius, std::string_view name, const GMFunction& callback)
{
    return Core::instance().geofence_add(latitude, longitude, radius, std::string(name), callback);
}
std::int32_t location_geofence_remove(std::int32_t geofence) { return Core::instance().geofence_remove(geofence); }
std::int32_t location_geofence_clear() { return Core::instance().geofence_clear(); }
std::int32_t location_geofence_count() { return Core::instance().geofence_count(); }
std::int32_t location_geofence_get_state(std::int32_t geofence) { return Core::instance().geofence_state(geofence); }

double location_distance(double lat1, double lon1, double lat2, double lon2) { return loc::distance(lat1, lon1, lat2, lon2); }
double location_bearing(double lat1, double lon1, double lat2, double lon2) { return loc::bearing(lat1, lon1, lat2, lon2); }
LocationPoint location_destination(double latitude, double longitude, double bearing, double distance)
{
    return loc::destination(latitude, longitude, bearing, distance);
}
