// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;

public record LocationData(boolean success, int error, String message, double latitude, double longitude, double accuracy, double altitude, boolean has_altitude, double altitude_accuracy, double ground_speed, boolean has_ground_speed, double ground_speed_accuracy, double course, boolean has_course, double course_accuracy, double timestamp, boolean is_mock, String provider) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 1;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        LocationDataCodec.write(b, this);
    }
}
