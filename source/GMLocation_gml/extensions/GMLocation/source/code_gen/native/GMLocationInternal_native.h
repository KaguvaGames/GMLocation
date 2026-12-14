// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class LocationError : std::int32_t
    {
        Ok = 0,
        InvalidArgument = -1,
        InvalidHandle = -2,
        PermissionDenied = -3,
        ServicesDisabled = -4,
        Unsupported = -5,
        Timeout = -6,
        Busy = -7,
        Unavailable = -8,
        NoActivity = -9,
        Cancelled = -10,
        Internal = -11
    };

    enum class LocationPermission : std::int32_t
    {
        NotDetermined = 0,
        Denied = 1,
        Restricted = 2,
        WhenInUse = 3,
        Always = 4
    };

    enum class LocationAccuracy : std::int32_t
    {
        Best = 0,
        High = 1,
        Balanced = 2,
        Low = 3,
        Passive = 4
    };

    enum class LocationGeofenceTransition : std::int32_t
    {
        Enter = 1,
        Exit = 2
    };

    enum class LocationGeofenceState : std::int32_t
    {
        Unknown = 0,
        Inside = 1,
        Outside = 2
    };

}


namespace gm_structs
{
    struct LocationOptions;
    struct LocationData;
    struct LocationPermissionResult;
    struct LocationHeading;
    struct LocationGeofenceEvent;
    struct LocationPoint;

    struct LocationOptions
    {
        std::optional<gm_enums::LocationAccuracy> accuracy;
        std::optional<std::int32_t> interval_ms;
        std::optional<std::int32_t> min_interval_ms;
        std::optional<double> distance_filter;
        std::optional<std::int32_t> timeout_ms;
        std::optional<std::int32_t> max_age_ms;
        std::optional<bool> background;
    };

    struct LocationData
    {
        bool success;
        std::int32_t error;
        std::string message;
        double latitude;
        double longitude;
        double accuracy;
        double altitude;
        bool has_altitude;
        double altitude_accuracy;
        double ground_speed;
        bool has_ground_speed;
        double ground_speed_accuracy;
        double course;
        bool has_course;
        double course_accuracy;
        double timestamp;
        bool is_mock;
        std::string provider;
    };

    struct LocationPermissionResult
    {
        bool granted;
        std::int32_t status;
        bool precise;
        std::int32_t error;
        std::string message;
    };

    struct LocationHeading
    {
        bool success;
        std::int32_t error;
        std::string message;
        double magnetic_heading;
        double true_heading;
        double accuracy;
        double timestamp;
    };

    struct LocationGeofenceEvent
    {
        std::int32_t geofence;
        std::string name;
        std::int32_t transition;
        double latitude;
        double longitude;
        double distance;
        double timestamp;
    };

    struct LocationPoint
    {
        double latitude;
        double longitude;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::LocationOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::LocationOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.accuracy);
        gm::wire::codec::writeValue(_buf, obj.interval_ms);
        gm::wire::codec::writeValue(_buf, obj.min_interval_ms);
        gm::wire::codec::writeValue(_buf, obj.distance_filter);
        gm::wire::codec::writeValue(_buf, obj.timeout_ms);
        gm::wire::codec::writeValue(_buf, obj.max_age_ms);
        gm::wire::codec::writeValue(_buf, obj.background);
    }

    template<>
    inline gm_structs::LocationOptions readValue<gm_structs::LocationOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LocationOptions obj;
        obj.accuracy = gm::wire::codec::readOptional<gm_enums::LocationAccuracy>(_buf);
        obj.interval_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.min_interval_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.distance_filter = gm::wire::codec::readOptional<double>(_buf);
        obj.timeout_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_age_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.background = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LocationData>(gm::byteio::IByteWriter& _buf, const gm_structs::LocationData& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.accuracy);
        gm::wire::codec::writeValue(_buf, obj.altitude);
        gm::wire::codec::writeValue(_buf, obj.has_altitude);
        gm::wire::codec::writeValue(_buf, obj.altitude_accuracy);
        gm::wire::codec::writeValue(_buf, obj.ground_speed);
        gm::wire::codec::writeValue(_buf, obj.has_ground_speed);
        gm::wire::codec::writeValue(_buf, obj.ground_speed_accuracy);
        gm::wire::codec::writeValue(_buf, obj.course);
        gm::wire::codec::writeValue(_buf, obj.has_course);
        gm::wire::codec::writeValue(_buf, obj.course_accuracy);
        gm::wire::codec::writeValue(_buf, obj.timestamp);
        gm::wire::codec::writeValue(_buf, obj.is_mock);
        gm::wire::codec::writeValue(_buf, obj.provider);
    }

    template<>
    inline gm_structs::LocationData readValue<gm_structs::LocationData>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LocationData obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        obj.accuracy = gm::wire::codec::readValue<double>(_buf);
        obj.altitude = gm::wire::codec::readValue<double>(_buf);
        obj.has_altitude = gm::wire::codec::readValue<bool>(_buf);
        obj.altitude_accuracy = gm::wire::codec::readValue<double>(_buf);
        obj.ground_speed = gm::wire::codec::readValue<double>(_buf);
        obj.has_ground_speed = gm::wire::codec::readValue<bool>(_buf);
        obj.ground_speed_accuracy = gm::wire::codec::readValue<double>(_buf);
        obj.course = gm::wire::codec::readValue<double>(_buf);
        obj.has_course = gm::wire::codec::readValue<bool>(_buf);
        obj.course_accuracy = gm::wire::codec::readValue<double>(_buf);
        obj.timestamp = gm::wire::codec::readValue<double>(_buf);
        obj.is_mock = gm::wire::codec::readValue<bool>(_buf);
        obj.provider = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LocationPermissionResult>(gm::byteio::IByteWriter& _buf, const gm_structs::LocationPermissionResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.granted);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.precise);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
    }

    template<>
    inline gm_structs::LocationPermissionResult readValue<gm_structs::LocationPermissionResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LocationPermissionResult obj;
        obj.granted = gm::wire::codec::readValue<bool>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.precise = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LocationHeading>(gm::byteio::IByteWriter& _buf, const gm_structs::LocationHeading& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.magnetic_heading);
        gm::wire::codec::writeValue(_buf, obj.true_heading);
        gm::wire::codec::writeValue(_buf, obj.accuracy);
        gm::wire::codec::writeValue(_buf, obj.timestamp);
    }

    template<>
    inline gm_structs::LocationHeading readValue<gm_structs::LocationHeading>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LocationHeading obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.magnetic_heading = gm::wire::codec::readValue<double>(_buf);
        obj.true_heading = gm::wire::codec::readValue<double>(_buf);
        obj.accuracy = gm::wire::codec::readValue<double>(_buf);
        obj.timestamp = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LocationGeofenceEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::LocationGeofenceEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.geofence);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.transition);
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.timestamp);
    }

    template<>
    inline gm_structs::LocationGeofenceEvent readValue<gm_structs::LocationGeofenceEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LocationGeofenceEvent obj;
        obj.geofence = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.transition = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.timestamp = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LocationPoint>(gm::byteio::IByteWriter& _buf, const gm_structs::LocationPoint& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.latitude);
        gm::wire::codec::writeValue(_buf, obj.longitude);
    }

    template<>
    inline gm_structs::LocationPoint readValue<gm_structs::LocationPoint>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LocationPoint obj;
        obj.latitude = gm::wire::codec::readValue<double>(_buf);
        obj.longitude = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::LocationOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::LocationData>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::LocationPermissionResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::LocationHeading>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::LocationGeofenceEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::LocationPoint>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

}

std::string location_get_version();
std::string location_last_error();
void location_shutdown();
bool location_is_supported();
bool location_services_enabled();
std::int32_t location_get_permission();
bool location_is_precise();
std::int32_t location_request_permission(bool always, const gm::wire::GMFunction& callback);
std::int32_t location_open_settings();
std::int32_t location_get_last_known(const gm::wire::GMFunction& callback);
std::int32_t location_get_current(const std::optional<gm_structs::LocationOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t location_start_updates(const std::optional<gm_structs::LocationOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t location_stop_updates();
bool location_is_updating();
gm_structs::LocationData location_get_latest();
std::int32_t location_simulate(const gm_structs::LocationData& data);
std::int32_t location_set_simulation(bool enabled);
bool location_is_simulation();
std::int32_t location_simulate_heading(double magnetic_heading, double true_heading);
bool location_heading_is_supported();
std::int32_t location_start_heading(double filter_degrees, const gm::wire::GMFunction& callback);
std::int32_t location_stop_heading();
std::int32_t location_geofence_add(double latitude, double longitude, double radius, std::string_view name, const gm::wire::GMFunction& callback);
std::int32_t location_geofence_remove(std::int32_t geofence);
std::int32_t location_geofence_clear();
std::int32_t location_geofence_count();
std::int32_t location_geofence_get_state(std::int32_t geofence);
double location_distance(double lat1, double lon1, double lat2, double lon2);
double location_bearing(double lat1, double lon1, double lat2, double lon2);
gm_structs::LocationPoint location_destination(double latitude, double longitude, double bearing, double distance);
