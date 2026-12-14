// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMLocation_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT char* __EXT_NATIVE__location_get_version();
GMEXPORT char* __EXT_NATIVE__location_last_error();
GMEXPORT double __EXT_NATIVE__location_shutdown();
GMEXPORT double __EXT_NATIVE__location_is_supported();
GMEXPORT double __EXT_NATIVE__location_services_enabled();
GMEXPORT double __EXT_NATIVE__location_get_permission();
GMEXPORT double __EXT_NATIVE__location_is_precise();
GMEXPORT double __EXT_NATIVE__location_request_permission(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__location_open_settings();
GMEXPORT double __EXT_NATIVE__location_get_last_known(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__location_get_current(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__location_start_updates(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__location_stop_updates();
GMEXPORT double __EXT_NATIVE__location_is_updating();
GMEXPORT double __EXT_NATIVE__location_get_latest(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__location_simulate(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__location_set_simulation(double enabled);
GMEXPORT double __EXT_NATIVE__location_is_simulation();
GMEXPORT double __EXT_NATIVE__location_simulate_heading(double magnetic_heading, double true_heading);
GMEXPORT double __EXT_NATIVE__location_heading_is_supported();
GMEXPORT double __EXT_NATIVE__location_start_heading(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__location_stop_heading();
GMEXPORT double __EXT_NATIVE__location_geofence_add(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__location_geofence_remove(double geofence);
GMEXPORT double __EXT_NATIVE__location_geofence_clear();
GMEXPORT double __EXT_NATIVE__location_geofence_count();
GMEXPORT double __EXT_NATIVE__location_geofence_get_state(double geofence);
GMEXPORT double __EXT_NATIVE__location_distance(double lat1, double lon1, double lat2, double lon2);
GMEXPORT double __EXT_NATIVE__location_bearing(double lat1, double lon1, double lat2, double lon2);
GMEXPORT double __EXT_NATIVE__location_destination(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);

