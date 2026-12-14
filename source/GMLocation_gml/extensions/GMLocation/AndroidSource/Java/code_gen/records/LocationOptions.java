// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;
import ${YYAndroidPackageName}.enums.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record LocationOptions(java.util.Optional<LocationAccuracy> accuracy, java.util.Optional<Integer> interval_ms, java.util.Optional<Integer> min_interval_ms, java.util.Optional<Double> distance_filter, java.util.Optional<Integer> timeout_ms, java.util.Optional<Integer> max_age_ms, java.util.Optional<Boolean> background) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 0;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        LocationOptionsCodec.write(b, this);
    }
}
