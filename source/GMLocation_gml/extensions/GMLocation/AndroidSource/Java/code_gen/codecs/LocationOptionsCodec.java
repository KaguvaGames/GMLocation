// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

public final class LocationOptionsCodec {
    private LocationOptionsCodec()
    {
    }
    public static LocationOptions read(ByteBuffer b)
    {
        java.util.Optional<LocationAccuracy> accuracy = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            LocationAccuracy __opt_accuracy = LocationAccuracy.from(GMExtWire.readI32(b));
            accuracy = java.util.Optional.ofNullable(__opt_accuracy);
        }

        java.util.Optional<Integer> interval_ms = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_interval_ms = GMExtWire.readI32(b);
            interval_ms = java.util.Optional.of(__opt_interval_ms);
        }

        java.util.Optional<Integer> min_interval_ms = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_min_interval_ms = GMExtWire.readI32(b);
            min_interval_ms = java.util.Optional.of(__opt_min_interval_ms);
        }

        java.util.Optional<Double> distance_filter = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_distance_filter = GMExtWire.readF64(b);
            distance_filter = java.util.Optional.of(__opt_distance_filter);
        }

        java.util.Optional<Integer> timeout_ms = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_timeout_ms = GMExtWire.readI32(b);
            timeout_ms = java.util.Optional.of(__opt_timeout_ms);
        }

        java.util.Optional<Integer> max_age_ms = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_max_age_ms = GMExtWire.readI32(b);
            max_age_ms = java.util.Optional.of(__opt_max_age_ms);
        }

        java.util.Optional<Boolean> background = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_background = GMExtWire.readBool(b);
            background = java.util.Optional.of(__opt_background);
        }

        return new LocationOptions(accuracy, interval_ms, min_interval_ms, distance_filter, timeout_ms, max_age_ms, background);
    }

    public static void write(GMExtWire.IByteWriter b, LocationOptions obj)
    {
        GMExtWire.writeBool(b, obj.accuracy() != null && obj.accuracy().isPresent());
        if (obj.accuracy() != null && obj.accuracy().isPresent())
        {
            GMExtWire.writeI32(b, obj.accuracy().get().value());
        }

        GMExtWire.writeBool(b, obj.interval_ms() != null && obj.interval_ms().isPresent());
        if (obj.interval_ms() != null && obj.interval_ms().isPresent())
        {
            GMExtWire.writeI32(b, obj.interval_ms().get());
        }

        GMExtWire.writeBool(b, obj.min_interval_ms() != null && obj.min_interval_ms().isPresent());
        if (obj.min_interval_ms() != null && obj.min_interval_ms().isPresent())
        {
            GMExtWire.writeI32(b, obj.min_interval_ms().get());
        }

        GMExtWire.writeBool(b, obj.distance_filter() != null && obj.distance_filter().isPresent());
        if (obj.distance_filter() != null && obj.distance_filter().isPresent())
        {
            GMExtWire.writeF64(b, obj.distance_filter().get());
        }

        GMExtWire.writeBool(b, obj.timeout_ms() != null && obj.timeout_ms().isPresent());
        if (obj.timeout_ms() != null && obj.timeout_ms().isPresent())
        {
            GMExtWire.writeI32(b, obj.timeout_ms().get());
        }

        GMExtWire.writeBool(b, obj.max_age_ms() != null && obj.max_age_ms().isPresent());
        if (obj.max_age_ms() != null && obj.max_age_ms().isPresent())
        {
            GMExtWire.writeI32(b, obj.max_age_ms().get());
        }

        GMExtWire.writeBool(b, obj.background() != null && obj.background().isPresent());
        if (obj.background() != null && obj.background().isPresent())
        {
            GMExtWire.writeBool(b, obj.background().get());
        }

    }
}