# GMLocation

Device location for GameMaker: GPS / Wi-Fi / cell positions, compass heading, geofences and distance helpers, one
`location_*` API on every platform. Built with extgen; events arrive through extgen callbacks (no polling).

| Platform | Service | Status (2026-12-22) |
|---|---|---|
| Windows | Windows.Devices.Geolocation (Windows 10 1709+) | Autotest **90/90 PASS** (Windows PC, runtime 2024.14.4.268); a real `get_last_known` answered from Wi-Fi |
| macOS | CoreLocation | Autotest **91/91 PASS** (Mac mini); location services are off there, so the real calls answered `ServicesDisabled` |
| HTML5 | Browser Geolocation API | Autotest **90/90 PASS** in headless Edge with a granted, emulated position, **91/91** with no permission; Live page checked |
| iOS | CoreLocation | **iPhone 13 (real phone): 11/11 PASS** (2026-12-23, phone round). The iOS 27 simulator does not start GameMaker apps (no UIScene) |
| Android | Fused Location Provider, falls back to LocationManager | Android emulator autotest **90/0**. **Pixel 9 (real phone): 12/12 PASS**: a person allowed precise location, real fix, updates, geofence, compass (see below) |
| Linux | none | Stub: every call reports `Unsupported`; the maths helpers and simulation work. **Not built yet** |

## When to use it

**A good choice for:**

- Games that need the player's real position, compass direction or distance walked, with the same functions on phones, Windows, macOS and the web.
- Testing a walking game at your desk: made-up positions go through the same callbacks as real ones.

**Better with something else:**

- Knowing only the player's country, for a language or a flag: GameMaker's os_get_region needs no permission question.
- Alerts while the game is closed: its geofences only work while the game is receiving positions.
- A server that needs a rough place for each player: GMMaxMind finds the country from the internet address, with no question to the player.

## Quick start

```gml
location_request_permission(false, function(_r) {
    if (!_r.granted) { show_debug_message("no location: " + _r.message); return; }
    location_start_updates({ accuracy: LocationAccuracy.High, interval_ms: 1000 }, function(_d) {
        if (!_d.success) { show_debug_message(_d.message); return; }
        show_debug_message(string(_d.latitude) + ", " + string(_d.longitude) + " +-" + string(_d.accuracy) + " m");
    });
});
```

Rules every call follows:

- Calls that start something return `LocationError.Ok` (0) or a negative `LocationError`. When they fail, their
  callback is **also** called once with that error, so a game can handle everything in the callback.
- Every async call answers its callback **exactly once** (updates and heading: once per reading until stopped).
- Callbacks run on the game thread, at the start of the next frame.
- Degrees (0 = north, 90 = east), metres, metres per second, Unix seconds (UTC).

## API

| Function | What it does |
|---|---|
| `location_get_version()`, `location_last_error()`, `location_shutdown()` | Version text; why the last call failed; stop everything (pending callbacks get `Cancelled`) |
| `location_is_supported()`, `location_services_enabled()` | Is there a location service; is it switched on for the device |
| `location_get_permission()`, `location_is_precise()` | A `LocationPermission`; false when the player chose "approximate" (Android 12+, iOS 14+) |
| `location_request_permission(always, cb)` | Shows the system dialog; `cb(LocationPermissionResult)` |
| `location_open_settings()` | Opens the system's location settings for the game (after a "Denied") |
| `location_get_last_known(cb)` | The position the device already has, at once (may be old or `Unavailable`) |
| `location_get_current(options, cb)` | One fresh position; `timeout_ms` (default 30 s) and `max_age_ms` |
| `location_start_updates(options, cb)` / `location_stop_updates()` / `location_is_updating()` | Continuous positions |
| `location_get_latest()` | The newest `LocationData` seen (or undefined) |
| `location_heading_is_supported()`, `location_start_heading(filter_deg, cb)`, `location_stop_heading()` | Compass |
| `location_geofence_add(lat, lon, radius, name, cb)` → id; `_remove`, `_clear`, `_count`, `_get_state` | Circular geofences: `cb(LocationGeofenceEvent)` on Enter / Exit |
| `location_distance`, `location_bearing`, `location_destination` | Great-circle maths (no permission needed) |
| `location_set_simulation(on)`, `location_simulate(LocationData)`, `location_simulate_heading(mag, true)` | Feed fake positions to every callback (tests, desk work); fixes carry `is_mock = true`, `provider = "simulated"` |

Structs: `LocationOptions` (accuracy, interval_ms, min_interval_ms, distance_filter, timeout_ms, max_age_ms,
background), `LocationData` (success, error, message, latitude, longitude, accuracy, altitude / has_altitude,
ground_speed / has_ground_speed, course / has_course, the accuracies, timestamp, is_mock, provider),
`LocationPermissionResult`, `LocationHeading`, `LocationGeofenceEvent`. Full comments are in
`source/GMLocation_gml/extensions/GMLocation/source/spec.gmidl`.

Geofences are checked by GMLocation itself against the positions it receives, the same on every platform: they only
fire while updates (or single requests) are delivering positions, and not while the game is closed.

## Permissions and store strings

The extension injects these; the texts are extension options (Extension → GMLocation → Options).

**Android manifest** (added automatically):

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<!-- only with the option "Android background location" -->
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
<uses-feature android:name="android.hardware.location" android:required="false" />
<uses-feature android:name="android.hardware.location.gps" android:required="false" />
<uses-feature android:name="android.hardware.location.network" android:required="false" />
<uses-feature android:name="android.hardware.sensor.compass" android:required="false" />
```

Gradle: `implementation 'com.google.android.gms:play-services-location:21.3.0'`. Without Play services (Huawei,
Fire) GMLocation uses Android's LocationManager. Background location needs Google Play's location declaration.

**iOS Info.plist** (added automatically):

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>(option "Location use text (when in use)")</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>(option "Location use text (always)")</string>
<!-- only with the option "iOS background updates" -->
<key>UIBackgroundModes</key><array><string>location</string></array>
```

Apple rejects vague texts: say what the game does with the location. `LocationOptions.background = true` keeps
updates running in the background on iOS (needs the background option; Always permission recommended).

**macOS:** GameMaker has no Info.plist injection for macOS. Add `NSLocationUsageDescription` and
`NSLocationWhenInUseUsageDescription` to the game's Info.plist (Game Options → macOS, or the built .app), or macOS
never shows the permission dialog.

**Windows:** the player allows location in Settings → Privacy → Location ("Let desktop apps access your location").
`location_open_settings()` opens that page.

**HTML5:** the page must be served over https (or from localhost). The browser asks on the first request.
`location_request_permission` asks by requesting one position. The compass uses `deviceorientation`; iOS Safari asks
for motion permission on the next tap after `location_start_heading`. Desktop browsers have no compass.

## Demo

`source/GMLocation_gml/GMLocation.yyp`: a menu with four pages (keys 1-4).

1. **Live position**: permission, current / last known position, updates, compass, simulation, settings.
2. **Geofences**: click the map to add a 40 m fence, right-click to remove; arrow keys walk in simulation.
3. **Distance tracker**: distance, time, average speed and the path (ignores jitter below half the accuracy).
4. **Self-test**: every check of `scr_gl_demo_checks` (R runs it again).

Autotest: start with `GMLOC_AUTOTEST=1` (or `-autotest`). It runs the self-test, visits every page in simulation,
saves `gmlocation_autotest_<room>.png` and writes `gmlocation_autotest_log.txt` ending in `done RESULT=PASS|FAIL`
(in a browser: the console).

Scripts:

- Windows: `tools/windows/gl_task.ps1` (runs `gl_run.ps1` as a scheduled task in the desktop session).
- macOS: `bash tools/mac/gl_run_mac.sh`.
- HTML5: `tools/html5/build_html5.ps1`, `serve.py`, `cdp.mjs` (`GEO=lat,lon,acc` grants and fakes a position;
  `CDP_PORT` picks the DevTools port).
- Android: `tools/build_android.ps1` (debug-key APK).

## HTML5 notes (runtime 2024.14.4.268)

`GMLocation.js` works around three faults of the HTML5 runner that break every extgen extension with callbacks.
It finds the runner's renamed functions in the game script at load time and does nothing if they are not found
(`location_get_version()` then says "HTML5 fixes missing"):

1. The generated GML passes `__GMLocation_invocation_handler` as a value; the HTML5 compiler reads it as an
   undefined instance variable ("unable to call function undefined"). GMLocation.js supplies that variable.
2. ExtensionCore keys callbacks by `int64(ptr(callback))`: on HTML5 `ptr()` of any function is 0, and `ds_map` hashes
   every int64 key alike, so every answer went to the first callback. GMLocation.js gives each function its own
   number and keys int64 values by their value.
3. `buffer_read(buffer_string)` stops at the buffer's used size, which JS writes don't raise: strings read "" and
   every later field shifts. GMLocation.js raises the used size of buffers it wrote before GameMaker reads them.

The proper fixes belong in extgen's templates (GML dispatcher and ExtensionCore). Also: while a browser watch runs,
`location_get_current` answers with the watch's newest position (Chromium does not answer a second request until
the position changes).

## Real phones (2026-12-22, 2026-12-23)

Pixel 9, Android, `tools/build_android.ps1 -PhoneTest` (the APK starts by itself, skips the simulated self-test that
passes everywhere else, and runs only what needs the phone and a person). A person answered the system question on
the phone with **Precise** and **While using the app**. The log holds no coordinates, only yes / no, accuracy and time.

| Check | Result |
|---|---|
| Permission question shown, answered in 3.8 s | `granted`, `WhenInUse`, `precise` = true; `location_get_permission()` agrees |
| `location_get_current` (High) | one answer, real fix from `fused` in 1.6 s, accuracy 16.9 m, with altitude |
| `location_start_updates` for 10 s | 2 positions (best 16.9 m); one transient `Unavailable` notice from Android's availability callback |
| `location_get_last_known` | answered, 16.9 m |
| Geofence around the player | `Enter` |
| Compass (`location_start_heading`) | 41 readings, accuracy 5 degrees |

Result: 12/12 PASS. The first try timed out because nobody answered the question while it was on screen; the APK
now logs while it waits and prints its key lines again before the result line.

iPhone 13, iOS, 2026-12-23: the same round, started with `GMLOC_PHONETEST=1` (`tools/mac/gl_ios_sim.sh` builds it for
the simulator, but the iOS 27 simulator stops GameMaker apps at launch). A person answered with **Precise** and
**Allow While Using App**.

| Check | Result |
|---|---|
| Permission question shown, answered after 49 s | `granted`, `WhenInUse`, `precise` = true; `location_get_permission()` agrees |
| `location_get_current` (High) | one answer, real fix from CoreLocation, accuracy 3.8 m, with altitude |
| `location_start_updates` for 10 s | 5 positions, best 3.7 m |
| `location_get_last_known` | answered, 3.8 m |
| Geofence around the player | `Enter` |
| Compass (`location_start_heading`) | 8 readings, accuracy 13.7 degrees |

Result: 11/11 PASS. Two earlier tries failed and were fixed: a 2.5 s timer answered "not decided" while the question
was still on screen (iOS 27 does not always make the game inactive under the question), and asking before the game is
active now waits until it is. Two tries where iOS never recorded an answer are not explained; the passing run used the
same build as the last of them.

## Not verified

- **Android:** only the "Precise / While using the app" answer was tried on the Pixel 9; "Approximate", "Don't allow"
  and the LocationManager fallback (no Play services) were not.
- **iOS:** only "Precise / Allow While Using App" was tried on the iPhone 13; "Approximate", "Don't Allow",
  Always and background updates were not. Two earlier runs got no answer from iOS, not explained.
- **Linux:** the stub is not built yet (waits for the Ubuntu VM).
- **Real GPS and compass hardware:** tried on the Pixel 9 and the iPhone 13 only (see above). Background updates and approximate-location
  answers are untested everywhere.

## Support

GMLocation is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMLocation: free to use, also in games you sell. Your game's credits must say "Uses GMLocation by Kaguva Games". See [LICENSE](LICENSE).
