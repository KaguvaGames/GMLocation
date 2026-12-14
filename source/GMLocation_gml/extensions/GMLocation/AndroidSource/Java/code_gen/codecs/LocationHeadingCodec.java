// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class LocationHeadingCodec {
    private LocationHeadingCodec()
    {
    }
    public static LocationHeading read(ByteBuffer b)
    {
        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        double magnetic_heading = GMExtWire.readF64(b);

        double true_heading = GMExtWire.readF64(b);

        double accuracy = GMExtWire.readF64(b);

        double timestamp = GMExtWire.readF64(b);

        return new LocationHeading(success, error, message, magnetic_heading, true_heading, accuracy, timestamp);
    }

    public static void write(GMExtWire.IByteWriter b, LocationHeading obj)
    {
        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeF64(b, obj.magnetic_heading());

        GMExtWire.writeF64(b, obj.true_heading());

        GMExtWire.writeF64(b, obj.accuracy());

        GMExtWire.writeF64(b, obj.timestamp());

    }
}