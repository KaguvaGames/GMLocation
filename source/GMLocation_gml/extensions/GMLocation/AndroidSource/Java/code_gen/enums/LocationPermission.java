// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum LocationPermission
{
    NotDetermined((int)0),
    Denied((int)1),
    Restricted((int)2),
    WhenInUse((int)3),
    Always((int)4);

    private final int value;
    private LocationPermission(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static LocationPermission from(int v)
    {
        switch (v)
        {
            case 0:
                return LocationPermission.NotDetermined;
            case 1:
                return LocationPermission.Denied;
            case 2:
                return LocationPermission.Restricted;
            case 3:
                return LocationPermission.WhenInUse;
            case 4:
                return LocationPermission.Always;
            default:
                return null;
        }
    }
}