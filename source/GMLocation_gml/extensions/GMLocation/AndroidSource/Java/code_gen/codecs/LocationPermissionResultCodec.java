// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class LocationPermissionResultCodec {
    private LocationPermissionResultCodec()
    {
    }
    public static LocationPermissionResult read(ByteBuffer b)
    {
        boolean granted = GMExtWire.readBool(b);

        int status = GMExtWire.readI32(b);

        boolean precise = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        return new LocationPermissionResult(granted, status, precise, error, message);
    }

    public static void write(GMExtWire.IByteWriter b, LocationPermissionResult obj)
    {
        GMExtWire.writeBool(b, obj.granted());

        GMExtWire.writeI32(b, obj.status());

        GMExtWire.writeBool(b, obj.precise());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

    }
}