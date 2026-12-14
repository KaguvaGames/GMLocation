// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.records.*;

public final class LocationDataCodec {
    private LocationDataCodec()
    {
    }
    public static LocationData read(ByteBuffer b)
    {
        boolean success = GMExtWire.readBool(b);

        int error = GMExtWire.readI32(b);

        String message = GMExtWire.readString(b);

        double latitude = GMExtWire.readF64(b);

        double longitude = GMExtWire.readF64(b);

        double accuracy = GMExtWire.readF64(b);

        double altitude = GMExtWire.readF64(b);

        boolean has_altitude = GMExtWire.readBool(b);

        double altitude_accuracy = GMExtWire.readF64(b);

        double ground_speed = GMExtWire.readF64(b);

        boolean has_ground_speed = GMExtWire.readBool(b);

        double ground_speed_accuracy = GMExtWire.readF64(b);

        double course = GMExtWire.readF64(b);

        boolean has_course = GMExtWire.readBool(b);

        double course_accuracy = GMExtWire.readF64(b);

        double timestamp = GMExtWire.readF64(b);

        boolean is_mock = GMExtWire.readBool(b);

        String provider = GMExtWire.readString(b);

        return new LocationData(success, error, message, latitude, longitude, accuracy, altitude, has_altitude, altitude_accuracy, ground_speed, has_ground_speed, ground_speed_accuracy, course, has_course, course_accuracy, timestamp, is_mock, provider);
    }

    public static void write(GMExtWire.IByteWriter b, LocationData obj)
    {
        GMExtWire.writeBool(b, obj.success());

        GMExtWire.writeI32(b, obj.error());

        GMExtWire.writeString(b, obj.message());

        GMExtWire.writeF64(b, obj.latitude());

        GMExtWire.writeF64(b, obj.longitude());

        GMExtWire.writeF64(b, obj.accuracy());

        GMExtWire.writeF64(b, obj.altitude());

        GMExtWire.writeBool(b, obj.has_altitude());

        GMExtWire.writeF64(b, obj.altitude_accuracy());

        GMExtWire.writeF64(b, obj.ground_speed());

        GMExtWire.writeBool(b, obj.has_ground_speed());

        GMExtWire.writeF64(b, obj.ground_speed_accuracy());

        GMExtWire.writeF64(b, obj.course());

        GMExtWire.writeBool(b, obj.has_course());

        GMExtWire.writeF64(b, obj.course_accuracy());

        GMExtWire.writeF64(b, obj.timestamp());

        GMExtWire.writeBool(b, obj.is_mock());

        GMExtWire.writeString(b, obj.provider());

    }
}