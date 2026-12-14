// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum LocationError
{
    Ok((int)0),
    InvalidArgument((int)-1),
    InvalidHandle((int)-2),
    PermissionDenied((int)-3),
    ServicesDisabled((int)-4),
    Unsupported((int)-5),
    Timeout((int)-6),
    Busy((int)-7),
    Unavailable((int)-8),
    NoActivity((int)-9),
    Cancelled((int)-10),
    Internal((int)-11);

    private final int value;
    private LocationError(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static LocationError from(int v)
    {
        switch (v)
        {
            case 0:
                return LocationError.Ok;
            case -1:
                return LocationError.InvalidArgument;
            case -2:
                return LocationError.InvalidHandle;
            case -3:
                return LocationError.PermissionDenied;
            case -4:
                return LocationError.ServicesDisabled;
            case -5:
                return LocationError.Unsupported;
            case -6:
                return LocationError.Timeout;
            case -7:
                return LocationError.Busy;
            case -8:
                return LocationError.Unavailable;
            case -9:
                return LocationError.NoActivity;
            case -10:
                return LocationError.Cancelled;
            case -11:
                return LocationError.Internal;
            default:
                return null;
        }
    }
}