// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMLocationInternal_native.h"
#include "GMLocationInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMLocation_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

GMEXPORT char* __EXT_NATIVE__location_get_version()
{
    static std::string __result;
    __result = location_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__location_last_error()
{
    static std::string __result;
    __result = location_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__location_shutdown()
{
    location_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__location_is_supported()
{
    auto&& __result = location_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_services_enabled()
{
    auto&& __result = location_services_enabled();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_get_permission()
{
    auto&& __result = location_get_permission();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_is_precise()
{
    auto&& __result = location_is_precise();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_request_permission(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: always, type: Bool
    bool always = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = location_request_permission(always, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_open_settings()
{
    auto&& __result = location_open_settings();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_get_last_known(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = location_get_last_known(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_get_current(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: optional<struct LocationOptions>
    std::optional<gm_structs::LocationOptions> options = gm::wire::codec::readOptional<gm_structs::LocationOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = location_get_current(options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_start_updates(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: options, type: optional<struct LocationOptions>
    std::optional<gm_structs::LocationOptions> options = gm::wire::codec::readOptional<gm_structs::LocationOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = location_start_updates(options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_stop_updates()
{
    auto&& __result = location_stop_updates();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_is_updating()
{
    auto&& __result = location_is_updating();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_get_latest(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = location_get_latest();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LocationData
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__location_simulate(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: struct LocationData
    gm_structs::LocationData data = gm::wire::codec::readValue<gm_structs::LocationData>(__br);

    auto&& __result = location_simulate(data);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_set_simulation(double enabled)
{
    auto&& __result = location_set_simulation(static_cast<bool>(enabled));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_is_simulation()
{
    auto&& __result = location_is_simulation();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_simulate_heading(double magnetic_heading, double true_heading)
{
    auto&& __result = location_simulate_heading(static_cast<double>(magnetic_heading), static_cast<double>(true_heading));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_heading_is_supported()
{
    auto&& __result = location_heading_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_start_heading(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: filter_degrees, type: Float64
    double filter_degrees = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = location_start_heading(filter_degrees, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_stop_heading()
{
    auto&& __result = location_stop_heading();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_geofence_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: latitude, type: Float64
    double latitude = gm::wire::codec::readValue<double>(__br);

    // field: longitude, type: Float64
    double longitude = gm::wire::codec::readValue<double>(__br);

    // field: radius, type: Float64
    double radius = gm::wire::codec::readValue<double>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = location_geofence_add(latitude, longitude, radius, name, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_geofence_remove(double geofence)
{
    auto&& __result = location_geofence_remove(static_cast<std::int32_t>(geofence));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_geofence_clear()
{
    auto&& __result = location_geofence_clear();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_geofence_count()
{
    auto&& __result = location_geofence_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_geofence_get_state(double geofence)
{
    auto&& __result = location_geofence_get_state(static_cast<std::int32_t>(geofence));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_distance(double lat1, double lon1, double lat2, double lon2)
{
    auto&& __result = location_distance(static_cast<double>(lat1), static_cast<double>(lon1), static_cast<double>(lat2), static_cast<double>(lon2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_bearing(double lat1, double lon1, double lat2, double lon2)
{
    auto&& __result = location_bearing(static_cast<double>(lat1), static_cast<double>(lon1), static_cast<double>(lat2), static_cast<double>(lon2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__location_destination(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: latitude, type: Float64
    double latitude = gm::wire::codec::readValue<double>(__br);

    // field: longitude, type: Float64
    double longitude = gm::wire::codec::readValue<double>(__br);

    // field: bearing, type: Float64
    double bearing = gm::wire::codec::readValue<double>(__br);

    // field: distance, type: Float64
    double distance = gm::wire::codec::readValue<double>(__br);

    auto&& __result = location_destination(latitude, longitude, bearing, distance);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LocationPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

