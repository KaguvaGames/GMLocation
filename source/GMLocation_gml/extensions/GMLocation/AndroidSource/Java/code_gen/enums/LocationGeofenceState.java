// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum LocationGeofenceState
{
    Unknown((int)0),
    Inside((int)1),
    Outside((int)2);

    private final int value;
    private LocationGeofenceState(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static LocationGeofenceState from(int v)
    {
        switch (v)
        {
            case 0:
                return LocationGeofenceState.Unknown;
            case 1:
                return LocationGeofenceState.Inside;
            case 2:
                return LocationGeofenceState.Outside;
            default:
                return null;
        }
    }
}