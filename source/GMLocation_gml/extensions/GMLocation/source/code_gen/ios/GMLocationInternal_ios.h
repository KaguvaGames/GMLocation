// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMLocationInternal : NSObject
- (char*)__EXT_NATIVE__location_get_version;
- (char*)__EXT_NATIVE__location_last_error;
- (double)__EXT_NATIVE__location_shutdown;
- (double)__EXT_NATIVE__location_is_supported;
- (double)__EXT_NATIVE__location_services_enabled;
- (double)__EXT_NATIVE__location_get_permission;
- (double)__EXT_NATIVE__location_is_precise;
- (double)__EXT_NATIVE__location_request_permission:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__location_open_settings;
- (double)__EXT_NATIVE__location_get_last_known:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__location_get_current:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__location_start_updates:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__location_stop_updates;
- (double)__EXT_NATIVE__location_is_updating;
- (double)__EXT_NATIVE__location_get_latest:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__location_simulate:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__location_set_simulation:(double)enabled;
- (double)__EXT_NATIVE__location_is_simulation;
- (double)__EXT_NATIVE__location_simulate_heading:(double)magnetic_heading arg1:(double)true_heading;
- (double)__EXT_NATIVE__location_heading_is_supported;
- (double)__EXT_NATIVE__location_start_heading:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__location_stop_heading;
- (double)__EXT_NATIVE__location_geofence_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__location_geofence_remove:(double)geofence;
- (double)__EXT_NATIVE__location_geofence_clear;
- (double)__EXT_NATIVE__location_geofence_count;
- (double)__EXT_NATIVE__location_geofence_get_state:(double)geofence;
- (double)__EXT_NATIVE__location_distance:(double)lat1 arg1:(double)lon1 arg2:(double)lat2 arg3:(double)lon2;
- (double)__EXT_NATIVE__location_bearing:(double)lat1 arg1:(double)lon1 arg2:(double)lat2 arg3:(double)lon2;
- (double)__EXT_NATIVE__location_destination:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMLocation_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end

