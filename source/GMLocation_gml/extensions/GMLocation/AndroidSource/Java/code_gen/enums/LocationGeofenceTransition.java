// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum LocationGeofenceTransition
{
    Enter((int)1),
    Exit((int)2);

    private final int value;
    private LocationGeofenceTransition(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static LocationGeofenceTransition from(int v)
    {
        switch (v)
        {
            case 1:
                return LocationGeofenceTransition.Enter;
            case 2:
                return LocationGeofenceTransition.Exit;
            default:
                return null;
        }
    }
}