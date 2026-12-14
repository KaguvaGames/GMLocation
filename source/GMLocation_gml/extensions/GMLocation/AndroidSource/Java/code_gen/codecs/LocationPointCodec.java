// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class LocationPointCodec {
    private LocationPointCodec()
    {
    }
    public static LocationPoint read(ByteBuffer b)
    {
        double latitude = GMExtWire.readF64(b);

        double longitude = GMExtWire.readF64(b);

        return new LocationPoint(latitude, longitude);
    }

    public static void write(GMExtWire.IByteWriter b, LocationPoint obj)
    {
        GMExtWire.writeF64(b, obj.latitude());

        GMExtWire.writeF64(b, obj.longitude());

    }
}