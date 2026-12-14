/**
 * @function_partial location_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial location_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial location_shutdown
 * @function_end
 */

/**
 * @function_partial location_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial location_services_enabled
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial location_get_permission
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_is_precise
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial location_request_permission
 * @param {Bool} always
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_open_settings
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_get_last_known
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_get_current
 * @param {Struct.LocationOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_start_updates
 * @param {Struct.LocationOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_stop_updates
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_is_updating
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial location_get_latest
 * @returns {Struct.LocationData}
 * @function_end
 */

/**
 * @function_partial location_simulate
 * @param {Struct.LocationData} data
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_set_simulation
 * @param {Bool} enabled
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_is_simulation
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial location_simulate_heading
 * @param {Real} magnetic_heading
 * @param {Real} true_heading
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_heading_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial location_start_heading
 * @param {Real} filter_degrees
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_stop_heading
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_geofence_add
 * @param {Real} latitude
 * @param {Real} longitude
 * @param {Real} radius
 * @param {String} name
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_geofence_remove
 * @param {Real} geofence
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_geofence_clear
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_geofence_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_geofence_get_state
 * @param {Real} geofence
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_distance
 * @param {Real} lat1
 * @param {Real} lon1
 * @param {Real} lat2
 * @param {Real} lon2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_bearing
 * @param {Real} lat1
 * @param {Real} lon1
 * @param {Real} lat2
 * @param {Real} lon2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial location_destination
 * @param {Real} latitude
 * @param {Real} longitude
 * @param {Real} bearing
 * @param {Real} distance
 * @returns {Struct.LocationPoint}
 * @function_end
 */

/**
 * @struct_partial LocationOptions
 * @member {Enum.LocationAccuracy} [accuracy]
 * @member {Real} [interval_ms]
 * @member {Real} [min_interval_ms]
 * @member {Real} [distance_filter]
 * @member {Real} [timeout_ms]
 * @member {Real} [max_age_ms]
 * @member {Bool} [background]
 * @struct_end
 */

/**
 * @struct_partial LocationData
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} latitude
 * @member {Real} longitude
 * @member {Real} accuracy
 * @member {Real} altitude
 * @member {Bool} has_altitude
 * @member {Real} altitude_accuracy
 * @member {Real} ground_speed
 * @member {Bool} has_ground_speed
 * @member {Real} ground_speed_accuracy
 * @member {Real} course
 * @member {Bool} has_course
 * @member {Real} course_accuracy
 * @member {Real} timestamp
 * @member {Bool} is_mock
 * @member {String} provider
 * @struct_end
 */

/**
 * @struct_partial LocationPermissionResult
 * @member {Bool} granted
 * @member {Real} status
 * @member {Bool} precise
 * @member {Real} error
 * @member {String} message
 * @struct_end
 */

/**
 * @struct_partial LocationHeading
 * @member {Bool} success
 * @member {Real} error
 * @member {String} message
 * @member {Real} magnetic_heading
 * @member {Real} true_heading
 * @member {Real} accuracy
 * @member {Real} timestamp
 * @struct_end
 */

/**
 * @struct_partial LocationGeofenceEvent
 * @member {Real} geofence
 * @member {String} name
 * @member {Real} transition
 * @member {Real} latitude
 * @member {Real} longitude
 * @member {Real} distance
 * @member {Real} timestamp
 * @struct_end
 */

/**
 * @struct_partial LocationPoint
 * @member {Real} latitude
 * @member {Real} longitude
 * @struct_end
 */

/**
 * @enum_partial LocationError
 * @member Ok
 * @member InvalidArgument
 * @member InvalidHandle
 * @member PermissionDenied
 * @member ServicesDisabled
 * @member Unsupported
 * @member Timeout
 * @member Busy
 * @member Unavailable
 * @member NoActivity
 * @member Cancelled
 * @member Internal
 * @enum_end
 */

/**
 * @enum_partial LocationPermission
 * @member NotDetermined
 * @member Denied
 * @member Restricted
 * @member WhenInUse
 * @member Always
 * @enum_end
 */

/**
 * @enum_partial LocationAccuracy
 * @member Best
 * @member High
 * @member Balanced
 * @member Low
 * @member Passive
 * @enum_end
 */

/**
 * @enum_partial LocationGeofenceTransition
 * @member Enter
 * @member Exit
 * @enum_end
 */

/**
 * @enum_partial LocationGeofenceState
 * @member Unknown
 * @member Inside
 * @member Outside
 * @enum_end
 */

