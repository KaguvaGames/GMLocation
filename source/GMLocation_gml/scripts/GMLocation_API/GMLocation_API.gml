// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum LocationError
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
}

enum LocationPermission
{
    NotDetermined = 0,
    Denied = 1,
    Restricted = 2,
    WhenInUse = 3,
    Always = 4
}

enum LocationAccuracy
{
    Best = 0,
    High = 1,
    Balanced = 2,
    Low = 3,
    Passive = 4
}

enum LocationGeofenceTransition
{
    Enter = 1,
    Exit = 2
}

enum LocationGeofenceState
{
    Unknown = 0,
    Inside = 1,
    Outside = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.LocationOptions}
 */
function LocationOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4026563656;

    self.accuracy = undefined;
    self.interval_ms = undefined;
    self.min_interval_ms = undefined;
    self.distance_filter = undefined;
    self.timeout_ms = undefined;
    self.max_age_ms = undefined;
    self.background = undefined;

}

/**
 * @returns {Struct.LocationData}
 */
function LocationData() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2944409830;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.latitude = undefined;
    self.longitude = undefined;
    self.accuracy = undefined;
    self.altitude = undefined;
    self.has_altitude = undefined;
    self.altitude_accuracy = undefined;
    self.ground_speed = undefined;
    self.has_ground_speed = undefined;
    self.ground_speed_accuracy = undefined;
    self.course = undefined;
    self.has_course = undefined;
    self.course_accuracy = undefined;
    self.timestamp = undefined;
    self.is_mock = undefined;
    self.provider = undefined;

}

/**
 * @returns {Struct.LocationPermissionResult}
 */
function LocationPermissionResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 874797512;

    self.granted = undefined;
    self.status = undefined;
    self.precise = undefined;
    self.error = undefined;
    self.message = undefined;

}

/**
 * @returns {Struct.LocationHeading}
 */
function LocationHeading() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3613837752;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.magnetic_heading = undefined;
    self.true_heading = undefined;
    self.accuracy = undefined;
    self.timestamp = undefined;

}

/**
 * @returns {Struct.LocationGeofenceEvent}
 */
function LocationGeofenceEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3252308312;

    self.geofence = undefined;
    self.name = undefined;
    self.transition = undefined;
    self.latitude = undefined;
    self.longitude = undefined;
    self.distance = undefined;
    self.timestamp = undefined;

}

/**
 * @returns {Struct.LocationPoint}
 */
function LocationPoint() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 526442264;

    self.latitude = undefined;
    self.longitude = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __LocationOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LocationOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LocationOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: accuracy, type: optional<enum LocationAccuracy>
        if (is_undefined(self.accuracy))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.accuracy)) show_error($"{_where} :: self.accuracy expected number", true);
            buffer_write(_buffer, buffer_s32, self.accuracy);
        }

        // field: interval_ms, type: optional<Int32>
        if (is_undefined(self.interval_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.interval_ms)) show_error($"{_where} :: self.interval_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.interval_ms);
        }

        // field: min_interval_ms, type: optional<Int32>
        if (is_undefined(self.min_interval_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_interval_ms)) show_error($"{_where} :: self.min_interval_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.min_interval_ms);
        }

        // field: distance_filter, type: optional<Float64>
        if (is_undefined(self.distance_filter))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.distance_filter)) show_error($"{_where} :: self.distance_filter expected number", true);
            buffer_write(_buffer, buffer_f64, self.distance_filter);
        }

        // field: timeout_ms, type: optional<Int32>
        if (is_undefined(self.timeout_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.timeout_ms)) show_error($"{_where} :: self.timeout_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.timeout_ms);
        }

        // field: max_age_ms, type: optional<Int32>
        if (is_undefined(self.max_age_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_age_ms)) show_error($"{_where} :: self.max_age_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_age_ms);
        }

        // field: background, type: optional<Bool>
        if (is_undefined(self.background))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.background)) show_error($"{_where} :: self.background expected bool", true);
            buffer_write(_buffer, buffer_bool, self.background);
        }

    }
}

/**
 * @func __LocationOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LocationOptions}
 * @ignore
 */
function __LocationOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LocationOptions();
    with (_inst)
    {
        // field: accuracy, type: optional<enum LocationAccuracy>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.accuracy = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.accuracy = undefined;
        }

        // field: interval_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.interval_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.interval_ms = undefined;
        }

        // field: min_interval_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_interval_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.min_interval_ms = undefined;
        }

        // field: distance_filter, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.distance_filter = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.distance_filter = undefined;
        }

        // field: timeout_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.timeout_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.timeout_ms = undefined;
        }

        // field: max_age_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_age_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_age_ms = undefined;
        }

        // field: background, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.background = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.background = undefined;
        }

    }

    return _inst;
}

/**
 * @func __LocationData_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LocationData} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LocationData_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

        // field: accuracy, type: Float64
        if (!is_numeric(self.accuracy)) show_error($"{_where} :: self.accuracy expected number", true);
        buffer_write(_buffer, buffer_f64, self.accuracy);

        // field: altitude, type: Float64
        if (!is_numeric(self.altitude)) show_error($"{_where} :: self.altitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.altitude);

        // field: has_altitude, type: Bool
        if (!is_bool(self.has_altitude)) show_error($"{_where} :: self.has_altitude expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_altitude);

        // field: altitude_accuracy, type: Float64
        if (!is_numeric(self.altitude_accuracy)) show_error($"{_where} :: self.altitude_accuracy expected number", true);
        buffer_write(_buffer, buffer_f64, self.altitude_accuracy);

        // field: ground_speed, type: Float64
        if (!is_numeric(self.ground_speed)) show_error($"{_where} :: self.ground_speed expected number", true);
        buffer_write(_buffer, buffer_f64, self.ground_speed);

        // field: has_ground_speed, type: Bool
        if (!is_bool(self.has_ground_speed)) show_error($"{_where} :: self.has_ground_speed expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_ground_speed);

        // field: ground_speed_accuracy, type: Float64
        if (!is_numeric(self.ground_speed_accuracy)) show_error($"{_where} :: self.ground_speed_accuracy expected number", true);
        buffer_write(_buffer, buffer_f64, self.ground_speed_accuracy);

        // field: course, type: Float64
        if (!is_numeric(self.course)) show_error($"{_where} :: self.course expected number", true);
        buffer_write(_buffer, buffer_f64, self.course);

        // field: has_course, type: Bool
        if (!is_bool(self.has_course)) show_error($"{_where} :: self.has_course expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_course);

        // field: course_accuracy, type: Float64
        if (!is_numeric(self.course_accuracy)) show_error($"{_where} :: self.course_accuracy expected number", true);
        buffer_write(_buffer, buffer_f64, self.course_accuracy);

        // field: timestamp, type: Float64
        if (!is_numeric(self.timestamp)) show_error($"{_where} :: self.timestamp expected number", true);
        buffer_write(_buffer, buffer_f64, self.timestamp);

        // field: is_mock, type: Bool
        if (!is_bool(self.is_mock)) show_error($"{_where} :: self.is_mock expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_mock);

        // field: provider, type: String
        if (!is_string(self.provider)) show_error($"{_where} :: self.provider expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.provider));
        buffer_write(_buffer, buffer_string, self.provider);

    }
}

/**
 * @func __LocationData_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LocationData}
 * @ignore
 */
function __LocationData_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LocationData();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

        // field: accuracy, type: Float64
        self.accuracy = buffer_read(_buffer, buffer_f64);

        // field: altitude, type: Float64
        self.altitude = buffer_read(_buffer, buffer_f64);

        // field: has_altitude, type: Bool
        self.has_altitude = bool(buffer_read(_buffer, buffer_bool));

        // field: altitude_accuracy, type: Float64
        self.altitude_accuracy = buffer_read(_buffer, buffer_f64);

        // field: ground_speed, type: Float64
        self.ground_speed = buffer_read(_buffer, buffer_f64);

        // field: has_ground_speed, type: Bool
        self.has_ground_speed = bool(buffer_read(_buffer, buffer_bool));

        // field: ground_speed_accuracy, type: Float64
        self.ground_speed_accuracy = buffer_read(_buffer, buffer_f64);

        // field: course, type: Float64
        self.course = buffer_read(_buffer, buffer_f64);

        // field: has_course, type: Bool
        self.has_course = bool(buffer_read(_buffer, buffer_bool));

        // field: course_accuracy, type: Float64
        self.course_accuracy = buffer_read(_buffer, buffer_f64);

        // field: timestamp, type: Float64
        self.timestamp = buffer_read(_buffer, buffer_f64);

        // field: is_mock, type: Bool
        self.is_mock = bool(buffer_read(_buffer, buffer_bool));

        // field: provider, type: String
        buffer_read(_buffer, buffer_u32);
        self.provider = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __LocationPermissionResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LocationPermissionResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LocationPermissionResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: granted, type: Bool
        if (!is_bool(self.granted)) show_error($"{_where} :: self.granted expected bool", true);
        buffer_write(_buffer, buffer_bool, self.granted);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: precise, type: Bool
        if (!is_bool(self.precise)) show_error($"{_where} :: self.precise expected bool", true);
        buffer_write(_buffer, buffer_bool, self.precise);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

    }
}

/**
 * @func __LocationPermissionResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LocationPermissionResult}
 * @ignore
 */
function __LocationPermissionResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LocationPermissionResult();
    with (_inst)
    {
        // field: granted, type: Bool
        self.granted = bool(buffer_read(_buffer, buffer_bool));

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: precise, type: Bool
        self.precise = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __LocationHeading_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LocationHeading} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LocationHeading_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: magnetic_heading, type: Float64
        if (!is_numeric(self.magnetic_heading)) show_error($"{_where} :: self.magnetic_heading expected number", true);
        buffer_write(_buffer, buffer_f64, self.magnetic_heading);

        // field: true_heading, type: Float64
        if (!is_numeric(self.true_heading)) show_error($"{_where} :: self.true_heading expected number", true);
        buffer_write(_buffer, buffer_f64, self.true_heading);

        // field: accuracy, type: Float64
        if (!is_numeric(self.accuracy)) show_error($"{_where} :: self.accuracy expected number", true);
        buffer_write(_buffer, buffer_f64, self.accuracy);

        // field: timestamp, type: Float64
        if (!is_numeric(self.timestamp)) show_error($"{_where} :: self.timestamp expected number", true);
        buffer_write(_buffer, buffer_f64, self.timestamp);

    }
}

/**
 * @func __LocationHeading_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LocationHeading}
 * @ignore
 */
function __LocationHeading_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LocationHeading();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: magnetic_heading, type: Float64
        self.magnetic_heading = buffer_read(_buffer, buffer_f64);

        // field: true_heading, type: Float64
        self.true_heading = buffer_read(_buffer, buffer_f64);

        // field: accuracy, type: Float64
        self.accuracy = buffer_read(_buffer, buffer_f64);

        // field: timestamp, type: Float64
        self.timestamp = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __LocationGeofenceEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LocationGeofenceEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LocationGeofenceEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: geofence, type: Int32
        if (!is_numeric(self.geofence)) show_error($"{_where} :: self.geofence expected number", true);
        buffer_write(_buffer, buffer_s32, self.geofence);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: transition, type: Int32
        if (!is_numeric(self.transition)) show_error($"{_where} :: self.transition expected number", true);
        buffer_write(_buffer, buffer_s32, self.transition);

        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: timestamp, type: Float64
        if (!is_numeric(self.timestamp)) show_error($"{_where} :: self.timestamp expected number", true);
        buffer_write(_buffer, buffer_f64, self.timestamp);

    }
}

/**
 * @func __LocationGeofenceEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LocationGeofenceEvent}
 * @ignore
 */
function __LocationGeofenceEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LocationGeofenceEvent();
    with (_inst)
    {
        // field: geofence, type: Int32
        self.geofence = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: transition, type: Int32
        self.transition = buffer_read(_buffer, buffer_s32);

        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: timestamp, type: Float64
        self.timestamp = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __LocationPoint_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LocationPoint} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LocationPoint_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: latitude, type: Float64
        if (!is_numeric(self.latitude)) show_error($"{_where} :: self.latitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.latitude);

        // field: longitude, type: Float64
        if (!is_numeric(self.longitude)) show_error($"{_where} :: self.longitude expected number", true);
        buffer_write(_buffer, buffer_f64, self.longitude);

    }
}

/**
 * @func __LocationPoint_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LocationPoint}
 * @ignore
 */
function __LocationPoint_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LocationPoint();
    with (_inst)
    {
        // field: latitude, type: Float64
        self.latitude = buffer_read(_buffer, buffer_f64);

        // field: longitude, type: Float64
        self.longitude = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function location_get_version (no wrapper is required)


// Skipping function location_last_error (no wrapper is required)


// Skipping function location_shutdown (no wrapper is required)


// Skipping function location_is_supported (no wrapper is required)


// Skipping function location_services_enabled (no wrapper is required)


// Skipping function location_get_permission (no wrapper is required)


// Skipping function location_is_precise (no wrapper is required)


/**
 * @param {Bool} _always
 * @param {Function} _callback
 * @returns {Real}
 */
function location_request_permission(_always, _callback)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLocation_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _always, type: Bool
    if (!is_bool(_always)) show_error($"{_GMFUNCTION_} :: _always expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _always);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __location_request_permission(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function location_open_settings (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function location_get_last_known(_callback)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLocation_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __location_get_last_known(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.LocationOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function location_get_current(_options, _callback)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLocation_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _options, type: optional<struct LocationOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 4026563656) show_error($"{_GMFUNCTION_} :: _options expected LocationOptions", true);
        __LocationOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __location_get_current(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Struct.LocationOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function location_start_updates(_options, _callback)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLocation_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _options, type: optional<struct LocationOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 4026563656) show_error($"{_GMFUNCTION_} :: _options expected LocationOptions", true);
        __LocationOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __location_start_updates(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function location_stop_updates (no wrapper is required)


// Skipping function location_is_updating (no wrapper is required)


/**
 * @returns {Struct.LocationData}
 */
function location_get_latest()
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __location_get_latest(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __LocationData_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Struct.LocationData} _data
 * @returns {Real}
 */
function location_simulate(_data)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: struct LocationData
    if (_data.__uid != 2944409830) show_error($"{_GMFUNCTION_} :: _data expected LocationData", true);
    __LocationData_encode(_data, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __location_simulate(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function location_set_simulation (no wrapper is required)


// Skipping function location_is_simulation (no wrapper is required)


// Skipping function location_simulate_heading (no wrapper is required)


// Skipping function location_heading_is_supported (no wrapper is required)


/**
 * @param {Real} _filter_degrees
 * @param {Function} _callback
 * @returns {Real}
 */
function location_start_heading(_filter_degrees, _callback)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLocation_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _filter_degrees, type: Float64
    if (!is_numeric(_filter_degrees)) show_error($"{_GMFUNCTION_} :: _filter_degrees expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _filter_degrees);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __location_start_heading(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function location_stop_heading (no wrapper is required)


/**
 * @param {Real} _latitude
 * @param {Real} _longitude
 * @param {Real} _radius
 * @param {String} _name
 * @param {Function} _callback
 * @returns {Real}
 */
function location_geofence_add(_latitude, _longitude, _radius, _name, _callback)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLocation_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _latitude, type: Float64
    if (!is_numeric(_latitude)) show_error($"{_GMFUNCTION_} :: _latitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _latitude);

    // param: _longitude, type: Float64
    if (!is_numeric(_longitude)) show_error($"{_GMFUNCTION_} :: _longitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _longitude);

    // param: _radius, type: Float64
    if (!is_numeric(_radius)) show_error($"{_GMFUNCTION_} :: _radius expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __location_geofence_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function location_geofence_remove (no wrapper is required)


// Skipping function location_geofence_clear (no wrapper is required)


// Skipping function location_geofence_count (no wrapper is required)


// Skipping function location_geofence_get_state (no wrapper is required)


// Skipping function location_distance (no wrapper is required)


// Skipping function location_bearing (no wrapper is required)


/**
 * @param {Real} _latitude
 * @param {Real} _longitude
 * @param {Real} _bearing
 * @param {Real} _distance
 * @returns {Struct.LocationPoint}
 */
function location_destination(_latitude, _longitude, _bearing, _distance)
{
    var __available__ = __GMLocation_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _latitude, type: Float64
    if (!is_numeric(_latitude)) show_error($"{_GMFUNCTION_} :: _latitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _latitude);

    // param: _longitude, type: Float64
    if (!is_numeric(_longitude)) show_error($"{_GMFUNCTION_} :: _longitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _longitude);

    // param: _bearing, type: Float64
    if (!is_numeric(_bearing)) show_error($"{_GMFUNCTION_} :: _bearing expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bearing);

    // param: _distance, type: Float64
    if (!is_numeric(_distance)) show_error($"{_GMFUNCTION_} :: _distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _distance);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __location_destination(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __LocationPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/// @ignore
function __GMLocation_get_decoders()
{
    static __decoders__ = [
        __LocationOptions_decode,
        __LocationData_decode,
        __LocationPermissionResult_decode,
        __LocationHeading_decode,
        __LocationGeofenceEvent_decode,
        __LocationPoint_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMLocation_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMLocation_invocation_handler, __GMLocation_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMLocation_is_available()
{
    static __available__ = extension_exists("GMLocation");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export LocationError, LocationPermission, LocationAccuracy, LocationGeofenceTransition, LocationGeofenceState, LocationOptions, LocationData, LocationPermissionResult, LocationHeading, LocationGeofenceEvent, LocationPoint, location_request_permission, location_get_last_known, location_get_current, location_start_updates, location_get_latest, location_simulate, location_start_heading, location_geofence_add, location_destination
