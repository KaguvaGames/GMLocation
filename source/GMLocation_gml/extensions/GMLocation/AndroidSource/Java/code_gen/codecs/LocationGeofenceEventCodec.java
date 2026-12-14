// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class LocationGeofenceEventCodec {
    private LocationGeofenceEventCodec()
    {
    }
    public static LocationGeofenceEvent read(ByteBuffer b)
    {
        int geofence = GMExtWire.readI32(b);

        String name = GMExtWire.readString(b);

        int transition = GMExtWire.readI32(b);

        double latitude = GMExtWire.readF64(b);

        double longitude = GMExtWire.readF64(b);

        double distance = GMExtWire.readF64(b);

        double timestamp = GMExtWire.readF64(b);

        return new LocationGeofenceEvent(geofence, name, transition, latitude, longitude, distance, timestamp);
    }

    public static void write(GMExtWire.IByteWriter b, LocationGeofenceEvent obj)
    {
        GMExtWire.writeI32(b, obj.geofence());

        GMExtWire.writeString(b, obj.name());

        GMExtWire.writeI32(b, obj.transition());

        GMExtWire.writeF64(b, obj.latitude());

        GMExtWire.writeF64(b, obj.longitude());

        GMExtWire.writeF64(b, obj.distance());

        GMExtWire.writeF64(b, obj.timestamp());

    }
}