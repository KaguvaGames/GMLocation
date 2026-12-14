// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};

import java.nio.ByteBuffer;
import java.util.*;
import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

public abstract class GMLocationInternal extends RunnerSocial implements GMLocationInterface {

    private final GMExtWire.DispatchQueue __dispatch_queue = new GMExtWire.DispatchQueue();
    public double __EXT_NATIVE__GMLocation_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __dispatch_queue.fetch(__ret_buffer);
    }

    public String __EXT_NATIVE__location_get_version()
    {
        String __result = location_get_version();
        return __result;
    }

    public String __EXT_NATIVE__location_last_error()
    {
        String __result = location_last_error();
        return __result;
    }

    public double __EXT_NATIVE__location_shutdown()
    {
        location_shutdown();
        return 0;
    }

    public double __EXT_NATIVE__location_is_supported()
    {
        boolean __result = location_is_supported();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__location_services_enabled()
    {
        boolean __result = location_services_enabled();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__location_get_permission()
    {
        int __result = location_get_permission();
        return (double)__result;
    }

    public double __EXT_NATIVE__location_is_precise()
    {
        boolean __result = location_is_precise();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__location_request_permission(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: always, type: Bool
        boolean always = GMExtWire.readBool(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = location_request_permission(always, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_open_settings()
    {
        int __result = location_open_settings();
        return (double)__result;
    }

    public double __EXT_NATIVE__location_get_last_known(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = location_get_last_known(callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_get_current(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: options, type: optional<struct LocationOptions>
        java.util.Optional<LocationOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            LocationOptions __opt_options = LocationOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = location_get_current(options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_start_updates(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: options, type: optional<struct LocationOptions>
        java.util.Optional<LocationOptions> options = java.util.Optional.empty();
        if (GMExtWire.readBool(__arg_buffer))
        {
            LocationOptions __opt_options = LocationOptionsCodec.read(__arg_buffer);
            options = java.util.Optional.of(__opt_options);
        }

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = location_start_updates(options, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_stop_updates()
    {
        int __result = location_stop_updates();
        return (double)__result;
    }

    public double __EXT_NATIVE__location_is_updating()
    {
        boolean __result = location_is_updating();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__location_get_latest(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        LocationData __result = location_get_latest();

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct LocationData
        LocationDataCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

    public double __EXT_NATIVE__location_simulate(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: data, type: struct LocationData
        LocationData data = LocationDataCodec.read(__arg_buffer);

        int __result = location_simulate(data);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_set_simulation(double enabled)
    {
        int __result = location_set_simulation(enabled != 0);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_is_simulation()
    {
        boolean __result = location_is_simulation();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__location_simulate_heading(double magnetic_heading, double true_heading)
    {
        int __result = location_simulate_heading((double)magnetic_heading, (double)true_heading);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_heading_is_supported()
    {
        boolean __result = location_heading_is_supported();
        return __result ? 1.0 : 0.0;
    }

    public double __EXT_NATIVE__location_start_heading(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: filter_degrees, type: Float64
        double filter_degrees = GMExtWire.readF64(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = location_start_heading(filter_degrees, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_stop_heading()
    {
        int __result = location_stop_heading();
        return (double)__result;
    }

    public double __EXT_NATIVE__location_geofence_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: latitude, type: Float64
        double latitude = GMExtWire.readF64(__arg_buffer);

        // field: longitude, type: Float64
        double longitude = GMExtWire.readF64(__arg_buffer);

        // field: radius, type: Float64
        double radius = GMExtWire.readF64(__arg_buffer);

        // field: name, type: String
        String name = GMExtWire.readString(__arg_buffer);

        // field: callback, type: Function
        GMFunction callback = GMExtWire.readGMFunction(__arg_buffer, __dispatch_queue);

        int __result = location_geofence_add(latitude, longitude, radius, name, callback);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_geofence_remove(double geofence)
    {
        int __result = location_geofence_remove((int)geofence);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_geofence_clear()
    {
        int __result = location_geofence_clear();
        return (double)__result;
    }

    public double __EXT_NATIVE__location_geofence_count()
    {
        int __result = location_geofence_count();
        return (double)__result;
    }

    public double __EXT_NATIVE__location_geofence_get_state(double geofence)
    {
        int __result = location_geofence_get_state((int)geofence);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_distance(double lat1, double lon1, double lat2, double lon2)
    {
        double __result = location_distance((double)lat1, (double)lon1, (double)lat2, (double)lon2);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_bearing(double lat1, double lon1, double lat2, double lon2)
    {
        double __result = location_bearing((double)lat1, (double)lon1, (double)lat2, (double)lon2);
        return (double)__result;
    }

    public double __EXT_NATIVE__location_destination(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        GMExtWire.order(__arg_buffer);

        // field: latitude, type: Float64
        double latitude = GMExtWire.readF64(__arg_buffer);

        // field: longitude, type: Float64
        double longitude = GMExtWire.readF64(__arg_buffer);

        // field: bearing, type: Float64
        double bearing = GMExtWire.readF64(__arg_buffer);

        // field: distance, type: Float64
        double distance = GMExtWire.readF64(__arg_buffer);

        LocationPoint __result = location_destination(latitude, longitude, bearing, distance);

        GMExtWire.order(__ret_buffer);
        GMExtWire.IByteWriter __ret_buffer_writer = new GMExtWire.GMBufferWriter(__ret_buffer);
        // return: __result, type: struct LocationPoint
        LocationPointCodec.write(__ret_buffer_writer, __result);

        return 0;
    }

}