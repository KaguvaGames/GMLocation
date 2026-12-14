package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.hardware.GeomagneticField;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.util.Log;
import android.view.Surface;
import android.view.WindowManager;

import com.google.android.gms.common.ConnectionResult;
import com.google.android.gms.common.GoogleApiAvailability;
import com.google.android.gms.location.FusedLocationProviderClient;
import com.google.android.gms.location.LocationAvailability;
import com.google.android.gms.location.LocationCallback;
import com.google.android.gms.location.LocationRequest;
import com.google.android.gms.location.LocationResult;
import com.google.android.gms.location.LocationServices;
import com.google.android.gms.location.Priority;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.TreeMap;

/**
 * GMLocation for Android: Google Play services' Fused Location Provider, or Android's LocationManager when Play
 * services is missing (Huawei devices, AOSP emulators). The behaviour mirrors the C++ core (source/src/native/
 * location_core.cpp) used on the other platforms and GMLocation.js (HTML5): keep the three in step.
 *
 * Threads: GML calls arrive on the game thread; location services and sensors are driven from the main looper.
 * State is guarded by `lock`; callbacks (GMFunction.call is thread-safe, delivered next frame) are called outside it,
 * and a GMFunction that will not be called again is released at once.
 */
public class GMLocation extends GMLocationInternal {
    private static final String TAG = "GMLocation";
    private static final String VERSION = "1.0.0";
    private static final int PERMISSION_REQUEST = 0x4C4F; // "LO"
    private static final int PERMISSION_REQUEST_BACKGROUND = 0x4C50;
    private static final String BACKGROUND = "android.permission.ACCESS_BACKGROUND_LOCATION";

    private static final int OK = 0, INVALID_ARGUMENT = -1, INVALID_HANDLE = -2, PERMISSION_DENIED = -3,
            SERVICES_DISABLED = -4, UNSUPPORTED = -5, TIMEOUT = -6, BUSY = -7, UNAVAILABLE = -8, NO_ACTIVITY = -9,
            CANCELLED = -10, INTERNAL = -11;
    private static final int PERM_NOT_DETERMINED = 0, PERM_DENIED = 1, PERM_WHEN_IN_USE = 3, PERM_ALWAYS = 4;
    private static final int ACC_HIGH = 1, ACC_BALANCED = 2, ACC_LOW = 3;
    private static final double EARTH_RADIUS = 6371008.8;

    private final Object lock = new Object();
    private final Handler main = new Handler(Looper.getMainLooper());
    private String lastError = "";

    private boolean simulation = false;
    private boolean updating = false;
    private GMFunction updatesCb = null;
    private Optional<LocationOptions> updatesOpts = Optional.empty();

    private static final class Single {
        GMFunction cb;
        int accuracy;
        Runnable timeout;
    }
    private final List<Single> singles = new ArrayList<>();

    private static final class Geofence {
        double lat, lon, radius;
        String name;
        GMFunction cb;
        int state = 0;
    }
    private final TreeMap<Integer, Geofence> fences = new TreeMap<>();
    private int nextFence = 1;

    private LocationData latest = null;

    private boolean permissionPending = false;
    private GMFunction permissionCb = null;
    private boolean permissionAlways = false;
    private int permissionToken = 0;

    private boolean headingOn = false;
    private GMFunction headingCb = null;
    private double headingFilter = 0;
    private double lastHeading = -1000;

    // main thread only
    private FusedLocationProviderClient fused = null;
    private LocationCallback fusedCallback = null;
    private final List<LocationListener> managerListeners = new ArrayList<>();
    private Demand applied = new Demand();
    private SensorEventListener sensorListener = null;
    private volatile double sensorAccuracy = -1;

    private static final class Demand {
        boolean active = false;
        int accuracy = ACC_HIGH;
        long intervalMs = 1000;
        long minIntervalMs = 500;
        float distanceFilter = 0;

        boolean same(Demand o) {
            return active == o.active && accuracy == o.accuracy && intervalMs == o.intervalMs
                    && minIntervalMs == o.minIntervalMs && distanceFilter == o.distanceFilter;
        }
    }

    // -------------------------------------------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------------------------------------------

    private static Activity activity() { return RunnerActivity.CurrentActivity; }

    private static Context context() {
        Activity a = activity();
        return a != null ? a.getApplicationContext() : null;
    }

    private static double nowUnix() { return System.currentTimeMillis() / 1000.0; }

    private static LocationData failure(int error, String message) {
        return new LocationData(false, error, message, 0, 0, -1, 0, false, -1, 0, false, -1, 0, false, -1, nowUnix(), false, "");
    }

    private static LocationPermissionResult permissionResult(int status, boolean precise, int error, String message) {
        boolean granted = status == PERM_WHEN_IN_USE || status == PERM_ALWAYS;
        return new LocationPermissionResult(granted, status, granted && precise, error, message);
    }

    private static LocationHeading headingFailure(int error, String message) {
        return new LocationHeading(false, error, message, 0, -1, -1, nowUnix());
    }

    private static double wrap360(double v) { v = v % 360.0; return v < 0 ? v + 360.0 : v; }

    private static double wrap180(double v) { v = (v + 180.0) % 360.0; if (v < 0) v += 360.0; return v - 180.0; }

    private static boolean finite(double v) { return !Double.isNaN(v) && !Double.isInfinite(v); }

    private static boolean validCoords(double lat, double lon) {
        return finite(lat) && finite(lon) && lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
    }

    private static void release(GMFunction f) {
        if (f != null) f.release();
    }

    private void setError(String message) {
        synchronized (lock) { lastError = message; }
        Log.w(TAG, message);
    }

    private LocationData toData(Location l) {
        double alt = 0, altAcc = -1, spd = 0, spdAcc = -1, crs = 0, crsAcc = -1;
        boolean hasAlt = l.hasAltitude(), hasSpd = l.hasSpeed(), hasCrs = l.hasBearing();
        if (hasAlt) alt = l.getAltitude();
        if (hasSpd) spd = l.getSpeed();
        if (hasCrs) crs = l.getBearing();
        if (Build.VERSION.SDK_INT >= 26) {
            if (l.hasVerticalAccuracy()) altAcc = l.getVerticalAccuracyMeters();
            if (l.hasSpeedAccuracy()) spdAcc = l.getSpeedAccuracyMetersPerSecond();
            if (l.hasBearingAccuracy()) crsAcc = l.getBearingAccuracyDegrees();
        }
        boolean mock = Build.VERSION.SDK_INT >= 31 ? l.isMock() : l.isFromMockProvider();
        String provider = l.getProvider() != null ? l.getProvider() : "";
        return new LocationData(true, OK, "", l.getLatitude(), l.getLongitude(), l.hasAccuracy() ? l.getAccuracy() : -1,
                alt, hasAlt, altAcc, spd, hasSpd, spdAcc, crs, hasCrs, crsAcc, l.getTime() / 1000.0, mock, provider);
    }

    private boolean playServices() {
        Context c = context();
        if (c == null) return false;
        try {
            return GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(c) == ConnectionResult.SUCCESS;
        } catch (Throwable t) {
            return false;
        }
    }

    // -------------------------------------------------------------------------------------------------------------
    // Permission
    // -------------------------------------------------------------------------------------------------------------

    private static boolean granted(Context c, String permission) {
        return c != null && c.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED;
    }

    private static boolean declared(Context c, String permission) {
        try {
            PackageInfo pi = c.getPackageManager().getPackageInfo(c.getPackageName(), PackageManager.GET_PERMISSIONS);
            return pi.requestedPermissions != null && Arrays.asList(pi.requestedPermissions).contains(permission);
        } catch (Exception e) {
            return false;
        }
    }

    private SharedPreferences prefs() {
        Context c = context();
        return c != null ? c.getSharedPreferences("gmlocation", Context.MODE_PRIVATE) : null;
    }

    private int realPermission() {
        Context c = context();
        if (c == null) return PERM_NOT_DETERMINED;
        boolean fine = granted(c, Manifest.permission.ACCESS_FINE_LOCATION);
        boolean coarse = granted(c, Manifest.permission.ACCESS_COARSE_LOCATION);
        if (fine || coarse) {
            boolean background = Build.VERSION.SDK_INT < 29 || granted(c, BACKGROUND);
            return background ? PERM_ALWAYS : PERM_WHEN_IN_USE;
        }
        // Android cannot tell "never asked" from "said no": the extension remembers whether it asked
        SharedPreferences p = prefs();
        return (p != null && p.getBoolean("asked", false)) ? PERM_DENIED : PERM_NOT_DETERMINED;
    }

    private boolean realPrecise() { return granted(context(), Manifest.permission.ACCESS_FINE_LOCATION); }

    private boolean isSimulation() {
        synchronized (lock) { return simulation; }
    }

    private LocationPermissionResult permissionNow(String deniedMessage) {
        boolean sim = isSimulation();
        int st = sim ? PERM_WHEN_IN_USE : realPermission();
        boolean ok = st == PERM_WHEN_IN_USE || st == PERM_ALWAYS;
        return permissionResult(st, sim || realPrecise(), ok ? OK : PERMISSION_DENIED, ok ? "" : deniedMessage);
    }

    private void finishPermission(LocationPermissionResult r, int token) {
        GMFunction cb;
        synchronized (lock) {
            if (!permissionPending || token != permissionToken) return;
            permissionPending = false;
            cb = permissionCb;
            permissionCb = null;
            if (r.error() != OK) lastError = r.message();
        }
        if (cb != null) {
            cb.call(r);
            cb.release();
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode != PERMISSION_REQUEST && requestCode != PERMISSION_REQUEST_BACKGROUND) return;
        final int token;
        final boolean always;
        synchronized (lock) {
            if (!permissionPending) return;
            token = permissionToken;
            always = permissionAlways;
        }
        SharedPreferences p = prefs();
        if (p != null) p.edit().putBoolean("asked", true).apply();
        if (requestCode == PERMISSION_REQUEST && always && realPermission() == PERM_WHEN_IN_USE && Build.VERSION.SDK_INT >= 29) {
            requestBackground(context(), token);
            return;
        }
        finishPermission(permissionNow("the player has not allowed location access"), token);
    }

    private void requestBackground(Context c, int token) {
        if (c == null || !declared(c, BACKGROUND)) {
            finishPermission(permissionResult(realPermission(), realPrecise(), OK,
                    "Always needs the extension option \"Android background location\": allowed while in use only"), token);
            return;
        }
        final Activity a = activity();
        if (a == null) {
            finishPermission(permissionNow("the game activity is not ready"), token);
            return;
        }
        // Android 11+ opens the app's location settings page; the answer comes back through onRequestPermissionsResult
        main.post(() -> a.requestPermissions(new String[]{BACKGROUND}, PERMISSION_REQUEST_BACKGROUND));
    }

    @Override
    public int location_request_permission(boolean always, GMFunction callback) {
        final int token;
        final boolean sim;
        synchronized (lock) {
            if (permissionPending) {
                lastError = "location_request_permission: a request is already waiting for the player";
                callback.call(permissionResult(PERM_NOT_DETERMINED, false, BUSY, lastError));
                callback.release();
                return BUSY;
            }
            permissionPending = true;
            permissionCb = callback;
            permissionAlways = always;
            token = ++permissionToken;
            sim = simulation;
        }
        if (sim) {
            finishPermission(permissionResult(PERM_WHEN_IN_USE, true, OK, ""), token);
            return OK;
        }
        final Activity a = activity();
        Context c = context();
        if (a == null || c == null) {
            finishPermission(permissionResult(PERM_NOT_DETERMINED, false, NO_ACTIVITY, "the game activity is not ready"), token);
            return NO_ACTIVITY;
        }
        int st = realPermission();
        if (st == PERM_ALWAYS || (st == PERM_WHEN_IN_USE && !always)) {
            finishPermission(permissionNow(""), token);
            return OK;
        }
        if (st == PERM_WHEN_IN_USE) { // Always wanted
            if (Build.VERSION.SDK_INT >= 29) requestBackground(c, token);
            else finishPermission(permissionNow(""), token);
            return OK;
        }
        final String[] wanted = new String[]{Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION};
        main.post(() -> a.requestPermissions(wanted, PERMISSION_REQUEST));
        return OK;
    }

    @Override
    public int location_get_permission() { return isSimulation() ? PERM_WHEN_IN_USE : realPermission(); }

    @Override
    public boolean location_is_precise() {
        if (isSimulation()) return true;
        int st = realPermission();
        return (st == PERM_WHEN_IN_USE || st == PERM_ALWAYS) && realPrecise();
    }

    @Override
    public int location_open_settings() {
        if (isSimulation()) return OK;
        final Activity a = activity();
        if (a == null) {
            setError("location_open_settings: the game activity is not ready");
            return NO_ACTIVITY;
        }
        final Intent intent;
        if (!servicesEnabled()) intent = new Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS);
        else intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", a.getPackageName(), null));
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        main.post(() -> {
            try {
                a.startActivity(intent);
            } catch (Exception e) {
                Log.w(TAG, "open settings: " + e);
            }
        });
        return OK;
    }

    // -------------------------------------------------------------------------------------------------------------
    // Library
    // -------------------------------------------------------------------------------------------------------------

    @Override
    public String location_get_version() {
        String backend = isSimulation() ? "simulation" : (playServices() ? "Fused Location Provider" : "LocationManager");
        return "GMLocation " + VERSION + " (" + backend + ")";
    }

    @Override
    public String location_last_error() {
        synchronized (lock) { return lastError; }
    }

    @Override
    public void location_shutdown() {
        List<GMFunction> cancel = new ArrayList<>();
        List<GMFunction> drop = new ArrayList<>();
        GMFunction perm = null;
        synchronized (lock) {
            for (Single s : singles) {
                main.removeCallbacks(s.timeout);
                cancel.add(s.cb);
            }
            singles.clear();
            updating = false;
            drop.add(updatesCb);
            updatesCb = null;
            headingOn = false;
            drop.add(headingCb);
            headingCb = null;
            for (Geofence g : fences.values()) drop.add(g.cb);
            fences.clear();
            if (permissionPending) perm = permissionCb;
            permissionCb = null;
            permissionPending = false;
            ++permissionToken;
            simulation = false;
        }
        main.post(() -> {
            setDemandOnMain(new Demand());
            stopSensorOnMain();
        });
        for (GMFunction cb : cancel) {
            cb.call(failure(CANCELLED, "location_shutdown was called"));
            cb.release();
        }
        if (perm != null) {
            perm.call(permissionResult(PERM_NOT_DETERMINED, false, CANCELLED, "location_shutdown was called"));
            perm.release();
        }
        for (GMFunction f : drop) release(f);
    }

    private boolean realSupported() {
        Context c = context();
        if (c == null) return false;
        return c.getPackageManager().hasSystemFeature(PackageManager.FEATURE_LOCATION)
                || c.getSystemService(Context.LOCATION_SERVICE) != null;
    }

    @Override
    public boolean location_is_supported() { return isSimulation() || realSupported(); }

    private boolean servicesEnabled() {
        Context c = context();
        if (c == null) return false;
        LocationManager lm = (LocationManager) c.getSystemService(Context.LOCATION_SERVICE);
        if (lm == null) return false;
        if (Build.VERSION.SDK_INT >= 28) return lm.isLocationEnabled();
        try {
            return lm.isProviderEnabled(LocationManager.GPS_PROVIDER) || lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER);
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    public boolean location_services_enabled() { return isSimulation() || servicesEnabled(); }

    // Ok when positions can be measured now; else the error, with lastError = "<fn>: <why>"
    private String lastWhy = "";

    private int canLocate(String fn) {
        if (isSimulation()) return OK;
        String why;
        int err;
        if (context() == null) { why = "the game activity is not ready"; err = NO_ACTIVITY; }
        else if (!realSupported()) { why = "no location service on this device"; err = UNSUPPORTED; }
        else if (!servicesEnabled()) { why = "location services are switched off on this device"; err = SERVICES_DISABLED; }
        else {
            int p = realPermission();
            if (p == PERM_WHEN_IN_USE || p == PERM_ALWAYS) return OK;
            why = p == PERM_NOT_DETERMINED ? "no location permission yet: call location_request_permission first"
                    : "the player has not allowed location access";
            err = PERMISSION_DENIED;
        }
        synchronized (lock) { lastWhy = why; }
        setError(fn + ": " + why);
        return err;
    }

    private String why() {
        synchronized (lock) { return lastWhy; }
    }

    // -------------------------------------------------------------------------------------------------------------
    // Positions
    // -------------------------------------------------------------------------------------------------------------

    @Override
    public int location_get_last_known(GMFunction callback) {
        int err = canLocate("location_get_last_known");
        if (err != OK) {
            callback.call(failure(err, why()));
            callback.release();
            return err;
        }
        if (isSimulation()) {
            callback.call(location_get_latest());
            callback.release();
            return OK;
        }
        main.post(() -> {
            try {
                if (playServices()) {
                    fusedClient().getLastLocation().addOnCompleteListener(task -> {
                        Location l = task.isSuccessful() ? task.getResult() : null;
                        if (l == null) l = managerLastKnown();
                        callback.call(l != null ? toData(l) : failure(UNAVAILABLE, "the device has no known position yet"));
                        callback.release();
                    });
                } else {
                    Location l = managerLastKnown();
                    callback.call(l != null ? toData(l) : failure(UNAVAILABLE, "the device has no known position yet"));
                    callback.release();
                }
            } catch (SecurityException e) {
                callback.call(failure(PERMISSION_DENIED, "the player has not allowed location access"));
                callback.release();
            }
        });
        return OK;
    }

    private Location managerLastKnown() {
        Context c = context();
        if (c == null) return null;
        LocationManager lm = (LocationManager) c.getSystemService(Context.LOCATION_SERVICE);
        if (lm == null) return null;
        Location best = null;
        for (String p : lm.getProviders(true)) {
            try {
                Location l = lm.getLastKnownLocation(p);
                if (l != null && (best == null || l.getTime() > best.getTime())) best = l;
            } catch (SecurityException ignored) {
            }
        }
        return best;
    }

    // Unknown LocationAccuracy values arrive as empty (the generated codec) and mean High, as on every platform
    private static int accuracyOf(Optional<LocationOptions> o) {
        if (o.isPresent() && o.get().accuracy() != null && o.get().accuracy().isPresent()) return o.get().accuracy().get().value();
        return ACC_HIGH;
    }

    @Override
    public int location_get_current(Optional<LocationOptions> options, GMFunction callback) {
        int err = canLocate("location_get_current");
        if (err != OK) {
            callback.call(failure(err, why()));
            callback.release();
            return err;
        }
        int timeout = 30000, maxAge = 0;
        if (options.isPresent()) {
            LocationOptions o = options.get();
            if (o.timeout_ms() != null && o.timeout_ms().isPresent() && o.timeout_ms().get() > 0) timeout = o.timeout_ms().get();
            if (o.max_age_ms() != null && o.max_age_ms().isPresent()) maxAge = Math.max(0, o.max_age_ms().get());
        }
        final Single s = new Single();
        s.cb = callback;
        s.accuracy = accuracyOf(options);
        synchronized (lock) {
            if (maxAge > 0 && latest != null && (nowUnix() - latest.timestamp()) * 1000.0 <= maxAge) {
                callback.call(latest);
                callback.release();
                return OK;
            }
            s.timeout = () -> {
                boolean mine;
                synchronized (lock) {
                    mine = singles.remove(s);
                    if (mine) lastError = "location_get_current: no position in time";
                }
                if (mine) {
                    s.cb.call(failure(TIMEOUT, "no position in time"));
                    s.cb.release();
                    applyDemand();
                }
            };
            singles.add(s);
        }
        main.postDelayed(s.timeout, timeout);
        applyDemand();
        return OK;
    }

    @Override
    public int location_start_updates(Optional<LocationOptions> options, GMFunction callback) {
        int err = canLocate("location_start_updates");
        if (err != OK) {
            callback.call(failure(err, why()));
            callback.release();
            return err;
        }
        GMFunction old;
        synchronized (lock) {
            old = updatesCb;
            updatesCb = callback;
            updatesOpts = options;
            updating = true;
        }
        release(old);
        applyDemand();
        return OK;
    }

    @Override
    public int location_stop_updates() {
        GMFunction old;
        synchronized (lock) {
            updating = false;
            old = updatesCb;
            updatesCb = null;
        }
        release(old);
        applyDemand();
        return OK;
    }

    @Override
    public boolean location_is_updating() {
        synchronized (lock) { return updating; }
    }

    @Override
    public LocationData location_get_latest() {
        synchronized (lock) {
            return latest != null ? latest : failure(UNAVAILABLE, "no position received yet");
        }
    }

    @Override
    public int location_simulate(LocationData d) {
        if (!validCoords(d.latitude(), d.longitude())) {
            setError("location_simulate: latitude must be -90..90 and longitude -180..180");
            return INVALID_ARGUMENT;
        }
        double ts = d.timestamp() > 0 ? d.timestamp() : nowUnix();
        String provider = d.provider() == null || d.provider().isEmpty() ? "simulated" : d.provider();
        String msg = d.message() == null ? "" : d.message();
        onFix(new LocationData(true, OK, msg, d.latitude(), d.longitude(), d.accuracy(), d.altitude(), d.has_altitude(),
                d.altitude_accuracy(), d.ground_speed(), d.has_ground_speed(), d.ground_speed_accuracy(), d.course(),
                d.has_course(), d.course_accuracy(), ts, true, provider));
        return OK;
    }

    @Override
    public int location_set_simulation(boolean enabled) {
        boolean heading;
        double filter;
        synchronized (lock) {
            if (simulation == enabled) return OK;
            simulation = enabled;
            heading = headingOn;
            filter = headingFilter;
        }
        applyDemand();
        if (heading) {
            final double f = filter;
            main.post(() -> {
                if (enabled) stopSensorOnMain();
                else startSensorOnMain(f);
            });
        }
        return OK;
    }

    @Override
    public boolean location_is_simulation() { return isSimulation(); }

    // From the services (main thread) and location_simulate (game thread)
    private void onFix(LocationData fix) {
        GMFunction ucb = null;
        List<GMFunction> done = new ArrayList<>();
        List<GMFunction> fenceCbs = new ArrayList<>();
        List<LocationGeofenceEvent> events = new ArrayList<>();
        synchronized (lock) {
            if (latest == null || fix.timestamp() >= latest.timestamp()) latest = fix;
            if (updating) ucb = updatesCb;
            // single requests take a fresh position (an old cached one first delivered by some services is skipped)
            double age = nowUnix() - fix.timestamp();
            for (Iterator<Single> it = singles.iterator(); it.hasNext(); ) {
                Single s = it.next();
                if (age <= 15.0 || fix.is_mock()) {
                    main.removeCallbacks(s.timeout);
                    done.add(s.cb);
                    it.remove();
                }
            }
            for (Map.Entry<Integer, Geofence> e : fences.entrySet()) {
                Geofence g = e.getValue();
                double d = location_distance(fix.latitude(), fix.longitude(), g.lat, g.lon);
                int now = d <= g.radius ? 1 : 2;
                if (now == g.state) continue;
                boolean first = g.state == 0;
                g.state = now;
                if (first && now == 2) continue; // starting outside is not an Exit
                fenceCbs.add(g.cb);
                events.add(new LocationGeofenceEvent(e.getKey(), g.name, now == 1 ? 1 : 2, fix.latitude(), fix.longitude(), d, fix.timestamp()));
            }
        }
        if (ucb != null) ucb.call(fix);
        for (GMFunction cb : done) {
            cb.call(fix);
            cb.release();
        }
        for (int i = 0; i < events.size(); i++) fenceCbs.get(i).call(events.get(i));
        if (!done.isEmpty()) applyDemand();
    }

    // A failure from the real service: ends waiting requests (unless transient) and goes to the updates callback
    private void onError(int error, String message, boolean transientError) {
        GMFunction ucb = null;
        List<GMFunction> done = new ArrayList<>();
        synchronized (lock) {
            if (simulation) return;
            lastError = message;
            if (updating) ucb = updatesCb;
            if (!transientError) {
                for (Single s : singles) {
                    main.removeCallbacks(s.timeout);
                    done.add(s.cb);
                }
                singles.clear();
            }
        }
        LocationData f = failure(error, message);
        if (ucb != null) ucb.call(f);
        for (GMFunction cb : done) {
            cb.call(f);
            cb.release();
        }
        if (!done.isEmpty()) applyDemand();
    }

    // --- what the service is asked for: the most demanding of updates + waiting single requests ---

    private void applyDemand() {
        final Demand d = new Demand();
        synchronized (lock) {
            if (!simulation) {
                if (updating) {
                    LocationOptions o = updatesOpts.orElse(null);
                    d.active = true;
                    d.accuracy = accuracyOf(updatesOpts);
                    if (o != null && o.interval_ms() != null && o.interval_ms().isPresent()) d.intervalMs = Math.max(0, o.interval_ms().get());
                    d.minIntervalMs = d.intervalMs / 2;
                    if (o != null && o.min_interval_ms() != null && o.min_interval_ms().isPresent()) d.minIntervalMs = Math.max(0, o.min_interval_ms().get());
                    if (o != null && o.distance_filter() != null && o.distance_filter().isPresent()) d.distanceFilter = (float) Math.max(0, o.distance_filter().get());
                }
                for (Single s : singles) {
                    if (!d.active) {
                        d.active = true;
                        d.accuracy = s.accuracy;
                        d.intervalMs = 1000;
                        d.minIntervalMs = 500;
                        d.distanceFilter = 0;
                    } else {
                        d.accuracy = Math.min(d.accuracy, s.accuracy);
                        d.intervalMs = Math.min(d.intervalMs, 1000);
                        d.minIntervalMs = Math.min(d.minIntervalMs, 500);
                        d.distanceFilter = 0;
                    }
                }
            }
        }
        main.post(() -> setDemandOnMain(d));
    }

    private FusedLocationProviderClient fusedClient() {
        if (fused == null) fused = LocationServices.getFusedLocationProviderClient(context());
        return fused;
    }

    private void setDemandOnMain(Demand d) {
        if (d.same(applied)) return;
        applied = d;
        Context c = context();
        if (fusedCallback != null && fused != null) fused.removeLocationUpdates(fusedCallback);
        fusedCallback = null;
        if (!managerListeners.isEmpty() && c != null) {
            LocationManager lm = (LocationManager) c.getSystemService(Context.LOCATION_SERVICE);
            for (LocationListener l : managerListeners) lm.removeUpdates(l);
        }
        managerListeners.clear();
        if (!d.active || c == null) return;
        try {
            if (playServices()) {
                int priority = d.accuracy <= ACC_HIGH ? Priority.PRIORITY_HIGH_ACCURACY
                        : d.accuracy == ACC_BALANCED ? Priority.PRIORITY_BALANCED_POWER_ACCURACY
                        : d.accuracy == ACC_LOW ? Priority.PRIORITY_LOW_POWER : Priority.PRIORITY_PASSIVE;
                LocationRequest req = new LocationRequest.Builder(priority, Math.max(0, d.intervalMs))
                        .setMinUpdateIntervalMillis(Math.max(0, d.minIntervalMs))
                        .setMinUpdateDistanceMeters(d.distanceFilter)
                        .build();
                fusedCallback = new LocationCallback() {
                    @Override
                    public void onLocationResult(LocationResult result) {
                        for (Location l : result.getLocations()) onFix(toData(l));
                    }

                    @Override
                    public void onLocationAvailability(LocationAvailability a) {
                        if (!a.isLocationAvailable()) onError(UNAVAILABLE, "no position right now (still trying)", true);
                    }
                };
                fusedClient().requestLocationUpdates(req, fusedCallback, Looper.getMainLooper())
                        .addOnFailureListener(e -> onError(UNAVAILABLE, "Fused Location Provider: " + e.getMessage(), false));
            } else {
                LocationManager lm = (LocationManager) c.getSystemService(Context.LOCATION_SERVICE);
                List<String> providers = new ArrayList<>();
                if (d.accuracy <= ACC_HIGH) {
                    providers.add(LocationManager.GPS_PROVIDER);
                    providers.add(LocationManager.NETWORK_PROVIDER);
                } else if (d.accuracy <= ACC_LOW) providers.add(LocationManager.NETWORK_PROVIDER);
                else providers.add(LocationManager.PASSIVE_PROVIDER);
                for (String p : providers) {
                    if (!lm.getAllProviders().contains(p)) continue;
                    LocationListener l = new LocationListener() {
                        @Override public void onLocationChanged(Location location) { onFix(toData(location)); }
                        @Override public void onProviderEnabled(String provider) {}
                        @Override public void onProviderDisabled(String provider) {
                            if (!servicesEnabled()) onError(SERVICES_DISABLED, "location services are switched off on this device", false);
                        }
                        @Override public void onStatusChanged(String provider, int status, Bundle extras) {}
                    };
                    lm.requestLocationUpdates(p, Math.max(0, d.intervalMs), d.distanceFilter, l, Looper.getMainLooper());
                    managerListeners.add(l);
                }
                if (managerListeners.isEmpty()) onError(UNSUPPORTED, "no location provider on this device", false);
            }
        } catch (SecurityException e) {
            onError(PERMISSION_DENIED, "the player has not allowed location access", false);
        } catch (Exception e) {
            onError(INTERNAL, "location updates failed: " + e.getMessage(), false);
        }
    }

    // -------------------------------------------------------------------------------------------------------------
    // Heading
    // -------------------------------------------------------------------------------------------------------------

    private static Sensor rotationSensor(SensorManager sm) {
        Sensor s = sm.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR);
        if (s == null) s = sm.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR);
        return s;
    }

    private boolean realHeadingSupported() {
        Context c = context();
        if (c == null) return false;
        SensorManager sm = (SensorManager) c.getSystemService(Context.SENSOR_SERVICE);
        return sm != null && rotationSensor(sm) != null;
    }

    @Override
    public boolean location_heading_is_supported() { return isSimulation() || realHeadingSupported(); }

    @Override
    public int location_start_heading(double filter_degrees, GMFunction callback) {
        if (!finite(filter_degrees) || filter_degrees < 0) {
            setError("location_start_heading: filter_degrees must be 0 or more");
            callback.call(headingFailure(INVALID_ARGUMENT, "filter_degrees must be 0 or more"));
            callback.release();
            return INVALID_ARGUMENT;
        }
        if (!location_heading_is_supported()) {
            setError("location_start_heading: this device has no compass");
            callback.call(headingFailure(UNSUPPORTED, "this device has no compass"));
            callback.release();
            return UNSUPPORTED;
        }
        GMFunction old;
        boolean sim;
        synchronized (lock) {
            old = headingCb;
            headingCb = callback;
            headingOn = true;
            headingFilter = filter_degrees;
            lastHeading = -1000;
            sim = simulation;
        }
        release(old);
        if (!sim) main.post(() -> startSensorOnMain(filter_degrees));
        return OK;
    }

    @Override
    public int location_stop_heading() {
        GMFunction old;
        synchronized (lock) {
            if (!headingOn) return OK;
            headingOn = false;
            old = headingCb;
            headingCb = null;
        }
        release(old);
        main.post(this::stopSensorOnMain);
        return OK;
    }

    @Override
    public int location_simulate_heading(double magnetic_heading, double true_heading) {
        if (!finite(magnetic_heading)) {
            setError("location_simulate_heading: heading must be a number");
            return INVALID_ARGUMENT;
        }
        synchronized (lock) { lastHeading = -1000; }
        double t = (finite(true_heading) && true_heading >= 0) ? wrap360(true_heading) : -1;
        onHeading(new LocationHeading(true, OK, "", wrap360(magnetic_heading), t, 0, nowUnix()));
        return OK;
    }

    private void onHeading(LocationHeading h) {
        GMFunction cb;
        synchronized (lock) {
            if (!headingOn) return;
            if (h.success() && lastHeading > -999 && Math.abs(wrap180(h.magnetic_heading() - lastHeading)) < headingFilter) return;
            if (h.success()) lastHeading = h.magnetic_heading();
            cb = headingCb;
        }
        if (cb != null) cb.call(h);
    }

    private void startSensorOnMain(double filter) {
        stopSensorOnMain();
        Context c = context();
        if (c == null) return;
        SensorManager sm = (SensorManager) c.getSystemService(Context.SENSOR_SERVICE);
        Sensor s = sm != null ? rotationSensor(sm) : null;
        if (s == null) return;
        final float[] rot = new float[9], remapped = new float[9], orient = new float[3];
        sensorListener = new SensorEventListener() {
            @Override
            public void onSensorChanged(SensorEvent e) {
                SensorManager.getRotationMatrixFromVector(rot, e.values);
                // the heading of the screen's top edge, whatever way the game is turned
                int x = SensorManager.AXIS_X, y = SensorManager.AXIS_Y;
                switch (displayRotation()) {
                    case Surface.ROTATION_90: x = SensorManager.AXIS_Y; y = SensorManager.AXIS_MINUS_X; break;
                    case Surface.ROTATION_180: x = SensorManager.AXIS_MINUS_X; y = SensorManager.AXIS_MINUS_Y; break;
                    case Surface.ROTATION_270: x = SensorManager.AXIS_MINUS_Y; y = SensorManager.AXIS_X; break;
                    default: break;
                }
                SensorManager.remapCoordinateSystem(rot, x, y, remapped);
                SensorManager.getOrientation(remapped, orient);
                double magnetic = wrap360(Math.toDegrees(orient[0]));
                double trueHeading = -1;
                LocationData l;
                synchronized (lock) { l = latest; }
                if (l != null) {
                    GeomagneticField f = new GeomagneticField((float) l.latitude(), (float) l.longitude(),
                            (float) (l.has_altitude() ? l.altitude() : 0), (long) (l.timestamp() * 1000));
                    trueHeading = wrap360(magnetic + f.getDeclination());
                }
                onHeading(new LocationHeading(true, OK, "", magnetic, trueHeading, sensorAccuracy, nowUnix()));
            }

            @Override
            public void onAccuracyChanged(Sensor sensor, int accuracy) {
                sensorAccuracy = accuracy == SensorManager.SENSOR_STATUS_ACCURACY_HIGH ? 5
                        : accuracy == SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM ? 15
                        : accuracy == SensorManager.SENSOR_STATUS_ACCURACY_LOW ? 30 : -1;
            }
        };
        sm.registerListener(sensorListener, s, SensorManager.SENSOR_DELAY_UI);
    }

    private void stopSensorOnMain() {
        if (sensorListener == null) return;
        Context c = context();
        SensorManager sm = c != null ? (SensorManager) c.getSystemService(Context.SENSOR_SERVICE) : null;
        if (sm != null) sm.unregisterListener(sensorListener);
        sensorListener = null;
    }

    @SuppressWarnings("deprecation")
    private static int displayRotation() {
        Activity a = activity();
        if (a == null) return Surface.ROTATION_0;
        try {
            if (Build.VERSION.SDK_INT >= 30) return a.getDisplay().getRotation();
            return ((WindowManager) a.getSystemService(Context.WINDOW_SERVICE)).getDefaultDisplay().getRotation();
        } catch (Exception e) {
            return Surface.ROTATION_0;
        }
    }

    // -------------------------------------------------------------------------------------------------------------
    // Geofences
    // -------------------------------------------------------------------------------------------------------------

    @Override
    public int location_geofence_add(double latitude, double longitude, double radius, String name, GMFunction callback) {
        if (!validCoords(latitude, longitude) || !finite(radius) || radius <= 0) {
            setError("location_geofence_add: latitude must be -90..90, longitude -180..180 and radius > 0");
            callback.release();
            return INVALID_ARGUMENT;
        }
        synchronized (lock) {
            if (nextFence >= Integer.MAX_VALUE) nextFence = 1;
            int id = nextFence++;
            Geofence g = new Geofence();
            g.lat = latitude;
            g.lon = longitude;
            g.radius = radius;
            g.name = name == null ? "" : name;
            g.cb = callback;
            fences.put(id, g);
            return id;
        }
    }

    @Override
    public int location_geofence_remove(int geofence) {
        Geofence g;
        synchronized (lock) {
            g = fences.remove(geofence);
            if (g == null) lastError = "location_geofence_remove: no geofence " + geofence;
        }
        if (g == null) return INVALID_HANDLE;
        release(g.cb);
        return OK;
    }

    @Override
    public int location_geofence_clear() {
        List<GMFunction> drop = new ArrayList<>();
        synchronized (lock) {
            for (Geofence g : fences.values()) drop.add(g.cb);
            fences.clear();
        }
        for (GMFunction f : drop) release(f);
        return OK;
    }

    @Override
    public int location_geofence_count() {
        synchronized (lock) { return fences.size(); }
    }

    @Override
    public int location_geofence_get_state(int geofence) {
        synchronized (lock) {
            Geofence g = fences.get(geofence);
            if (g == null) {
                lastError = "location_geofence_get_state: no geofence " + geofence;
                return INVALID_HANDLE;
            }
            return g.state;
        }
    }

    // -------------------------------------------------------------------------------------------------------------
    // Maths (the same formulas as the C++ core and GMLocation.js)
    // -------------------------------------------------------------------------------------------------------------

    @Override
    public double location_distance(double lat1, double lon1, double lat2, double lon2) {
        double p1 = Math.toRadians(lat1), p2 = Math.toRadians(lat2);
        double dp = Math.toRadians(lat2 - lat1), dl = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dp / 2) * Math.sin(dp / 2) + Math.cos(p1) * Math.cos(p2) * Math.sin(dl / 2) * Math.sin(dl / 2);
        return 2.0 * EARTH_RADIUS * Math.atan2(Math.sqrt(a), Math.sqrt(Math.max(0.0, 1.0 - a)));
    }

    @Override
    public double location_bearing(double lat1, double lon1, double lat2, double lon2) {
        double p1 = Math.toRadians(lat1), p2 = Math.toRadians(lat2), dl = Math.toRadians(lon2 - lon1);
        double y = Math.sin(dl) * Math.cos(p2);
        double x = Math.cos(p1) * Math.sin(p2) - Math.sin(p1) * Math.cos(p2) * Math.cos(dl);
        if (x == 0.0 && y == 0.0) return 0.0;
        return wrap360(Math.toDegrees(Math.atan2(y, x)));
    }

    @Override
    public LocationPoint location_destination(double latitude, double longitude, double bearing, double distance) {
        double d = distance / EARTH_RADIUS, b = Math.toRadians(bearing);
        double p1 = Math.toRadians(latitude), l1 = Math.toRadians(longitude);
        double sp2 = Math.sin(p1) * Math.cos(d) + Math.cos(p1) * Math.sin(d) * Math.cos(b);
        double p2 = Math.asin(Math.max(-1.0, Math.min(1.0, sp2)));
        double l2 = l1 + Math.atan2(Math.sin(b) * Math.sin(d) * Math.cos(p1), Math.cos(d) - Math.sin(p1) * sp2);
        return new LocationPoint(Math.max(-90.0, Math.min(90.0, Math.toDegrees(p2))), wrap180(Math.toDegrees(l2)));
    }

    // -------------------------------------------------------------------------------------------------------------
    // Activity lifecycle
    // -------------------------------------------------------------------------------------------------------------

    @Override
    public void onResume() {
        // Back from the settings page (Android 11+ "Allow all the time"): answer a request that is still waiting.
        // onRequestPermissionsResult normally answers first; this covers the cases where Android sends nothing.
        final int token;
        synchronized (lock) {
            if (!permissionPending) return;
            token = permissionToken;
        }
        main.postDelayed(() -> finishPermission(permissionNow("the player has not allowed location access"), token), 1500);
    }

    @Override
    public void onDestroy() {
        location_shutdown();
    }
}
