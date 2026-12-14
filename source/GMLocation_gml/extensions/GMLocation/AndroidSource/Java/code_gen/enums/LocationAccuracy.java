// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum LocationAccuracy
{
    Best((int)0),
    High((int)1),
    Balanced((int)2),
    Low((int)3),
    Passive((int)4);

    private final int value;
    private LocationAccuracy(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static LocationAccuracy from(int v)
    {
        switch (v)
        {
            case 0:
                return LocationAccuracy.Best;
            case 1:
                return LocationAccuracy.High;
            case 2:
                return LocationAccuracy.Balanced;
            case 3:
                return LocationAccuracy.Low;
            case 4:
                return LocationAccuracy.Passive;
            default:
                return null;
        }
    }
}