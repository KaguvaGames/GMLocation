// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import java.util.Optional;

public interface GMLocationInterface {
    public String location_get_version();
    public String location_last_error();
    public void location_shutdown();
    public boolean location_is_supported();
    public boolean location_services_enabled();
    public int location_get_permission();
    public boolean location_is_precise();
    public int location_request_permission(boolean always, GMFunction callback);
    public int location_open_settings();
    public int location_get_last_known(GMFunction callback);
    public int location_get_current(java.util.Optional<LocationOptions> options, GMFunction callback);
    public int location_start_updates(java.util.Optional<LocationOptions> options, GMFunction callback);
    public int location_stop_updates();
    public boolean location_is_updating();
    public LocationData location_get_latest();
    public int location_simulate(LocationData data);
    public int location_set_simulation(boolean enabled);
    public boolean location_is_simulation();
    public int location_simulate_heading(double magnetic_heading, double true_heading);
    public boolean location_heading_is_supported();
    public int location_start_heading(double filter_degrees, GMFunction callback);
    public int location_stop_heading();
    public int location_geofence_add(double latitude, double longitude, double radius, String name, GMFunction callback);
    public int location_geofence_remove(int geofence);
    public int location_geofence_clear();
    public int location_geofence_count();
    public int location_geofence_get_state(int geofence);
    public double location_distance(double lat1, double lon1, double lat2, double lon2);
    public double location_bearing(double lat1, double lon1, double lat2, double lon2);
    public LocationPoint location_destination(double latitude, double longitude, double bearing, double distance);
}