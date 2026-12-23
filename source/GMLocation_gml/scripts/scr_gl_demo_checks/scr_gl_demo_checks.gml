// GMLocation demo: the self-test. Callbacks arrive on later frames, so the test is a list of steps run one after
// another: a step starts, the runner waits until it is ready (or its time is up), then the step checks what arrived.
// Most steps use simulation mode, so they give the same answers on every platform, with or without a GPS.

#macro GL_LONDON_LAT 51.5074
#macro GL_LONDON_LON -0.1278
#macro GL_PARIS_LAT 48.8566
#macro GL_PARIS_LON 2.3522

/// Runs the steps of gl_test_steps(); call tick() every frame until `finished`.
/// `on_result(check)` (optional) is called for every check as it is recorded.
function GlTestRunner(_on_result = undefined) constructor
{
    results = [];
    on_result = _on_result;
    steps = gl_test_steps();
    step_index = -1;
    step_started = 0;
    finished = false;
    global.gl_test_hits = {}; // callback name -> how many times it was called
    global.gl_test_last = {}; // callback name -> the last value it received
    global.gl_test_fence_events = [];
    // GML compares numbers with a tolerance (math_get_epsilon, 0.00001): the test wants exact comparisons
    saved_epsilon = math_get_epsilon();
    math_set_epsilon(0);
    saved = {};   // values a step keeps for a later one

    static check = function(_name, _pass, _detail = "")
    {
        var _c = {name: _name, pass: _pass, detail: string(_detail)};
        array_push(results, _c);
        if (!is_undefined(on_result)) on_result(_c);
    };
    static equal = function(_name, _value, _want)
    {
        check(_name, _value == _want, "got " + string(_value) + ", want " + string(_want));
    };
    static near = function(_name, _value, _want, _tolerance)
    {
        check(_name, is_numeric(_value) && abs(_value - _want) <= _tolerance,
            "got " + (is_numeric(_value) ? string_format(_value, 1, 7) : string(_value)) + ", want " + string_format(_want, 1, 7) + " +-" + string(_tolerance));
    };
    static error_is = function(_name, _value, _want)
    {
        check(_name, _value == _want, "got " + gl_error_name(_value) + ", want " + gl_error_name(_want));
    };

    /// A callback that counts its calls and keeps the last value, under `_key`
    static counter = function(_key)
    {
        global.gl_test_hits[$ _key] = 0;
        return method({key: _key}, gl_test_counter_cb);
    };
    static count = function(_key) { return global.gl_test_hits[$ _key] ?? 0; };
    static got = function(_key) { return global.gl_test_last[$ _key]; };

    static tick = function()
    {
        if (finished) return;
        var _elapsed = current_time - step_started;
        if (step_index >= 0)
        {
            var _s = steps[step_index];
            var _ready = _elapsed >= _s.min_ms && method(self, _s.ready)();
            if (!_ready && _elapsed < _s.max_ms) return;
            method(self, _s.finish)();
        }
        step_index++;
        if (step_index >= array_length(steps)) { finished = true; math_set_epsilon(saved_epsilon); return; }
        step_started = current_time;
        method(self, steps[step_index].start)();
    };

    static passed = function()
    {
        var _n = 0;
        for (var _i = 0; _i < array_length(results); _i++) if (results[_i].pass) _n++;
        return _n;
    };
}

/// A step: start() runs once; the runner waits at least min_ms, then until ready() or max_ms; then finish()
function gl_step(_name, _start, _ready = undefined, _finish = undefined, _min_ms = 0, _max_ms = 5000)
{
    return {
        name: _name, start: _start, min_ms: _min_ms, max_ms: _max_ms,
        ready: _ready ?? function() { return true; },
        finish: _finish ?? function() {},
    };
}

function gl_test_steps()
{
    return [
        // --- no callbacks -------------------------------------------------------------------------------------------
        gl_step("maths and arguments", function()
        {
            var _v = location_get_version();
            check("version is a string", is_string(_v) && string_length(_v) > 0, _v);

            near("distance London-Paris (m)", location_distance(GL_LONDON_LAT, GL_LONDON_LON, GL_PARIS_LAT, GL_PARIS_LON), 343556.53488, 0.01);
            near("bearing London-Paris (deg)", location_bearing(GL_LONDON_LAT, GL_LONDON_LON, GL_PARIS_LAT, GL_PARIS_LON), 148.1156169, 0.000001);
            near("distance half the equator", location_distance(0, 0, 0, 180), 20015114.442, 0.01);
            near("distance Sydney-New York", location_distance(-33.8688, 151.2093, 40.7128, -74.0060), 15988777.59, 0.5);
            near("bearing Sydney-New York", location_bearing(-33.8688, 151.2093, 40.7128, -74.0060), 65.6024, 0.0001);
            near("distance 0.0005 deg at the equator", location_distance(0, 0, 0, 0.0005), 55.5975, 0.0001);
            equal("distance to the same point", location_distance(10, 20, 10, 20), 0);
            equal("bearing to the same point", location_bearing(10, 20, 10, 20), 0);
            near("bearing due east", location_bearing(0, 0, 0, 1), 90, 0.000001);
            near("bearing due north", location_bearing(0, 0, 1, 0), 0, 0.000001);

            var _p = location_destination(0, 179.9, 90, 50000);
            near("destination over the date line: latitude", _p.latitude, 0, 0.000001);
            near("destination over the date line: longitude", _p.longitude, -179.65034, 0.00001);
            var _d = location_distance(GL_LONDON_LAT, GL_LONDON_LON, GL_PARIS_LAT, GL_PARIS_LON);
            var _b = location_bearing(GL_LONDON_LAT, GL_LONDON_LON, GL_PARIS_LAT, GL_PARIS_LON);
            _p = location_destination(GL_LONDON_LAT, GL_LONDON_LON, _b, _d);
            near("destination round trip: latitude", _p.latitude, GL_PARIS_LAT, 0.000000001);
            near("destination round trip: longitude", _p.longitude, GL_PARIS_LON, 0.000000001);

            error_is("geofence_add latitude 91", location_geofence_add(91, 0, 100, "bad", function(_e) {}), LocationError.InvalidArgument);
            check("  ...and last_error says why", string_length(location_last_error()) > 0, location_last_error());
            error_is("geofence_add radius 0", location_geofence_add(0, 0, 0, "bad", function(_e) {}), LocationError.InvalidArgument);
            error_is("geofence_add longitude 181", location_geofence_add(0, 181, 10, "bad", function(_e) {}), LocationError.InvalidArgument);
            error_is("geofence_remove unknown id", location_geofence_remove(999999), LocationError.InvalidHandle);
            error_is("geofence_get_state unknown id", location_geofence_get_state(999999), LocationError.InvalidHandle);
            error_is("simulate latitude 100", location_simulate(gl_make_fix(100, 0)), LocationError.InvalidArgument);
            check("get_latest returns a LocationData", is_struct(location_get_latest()));
            error_is("simulate_heading NaN", location_simulate_heading(NaN, -1), LocationError.InvalidArgument);
            // ExtensionCore tells callbacks apart by int64(ptr(function)): they must differ
            var _h1 = int64(ptr(gl_test_counter_cb)), _h2 = int64(ptr(gl_test_fence_cb));
            var _h3 = int64(ptr(method({key: "a"}, gl_test_counter_cb))), _h4 = int64(ptr(method({key: "b"}, gl_test_counter_cb)));
            check("callback handles differ", _h1 != _h2 && _h3 != _h4 && _h1 != _h3, string(_h1) + " " + string(_h2) + " " + string(_h3) + " " + string(_h4));
        }),

        // --- the real service: whatever this machine has, every request answers exactly once -----------------------
        gl_step("platform (real service)", function()
        {
            location_set_simulation(false);
            var _perm = location_get_permission();
            check("permission is a LocationPermission", _perm >= LocationPermission.NotDetermined && _perm <= LocationPermission.Always, gl_permission_name(_perm));
            check("is_supported / services_enabled answer", is_numeric(location_is_supported()) && is_numeric(location_services_enabled()),
                "supported=" + string(location_is_supported()) + " services=" + string(location_services_enabled())
                + " permission=" + gl_permission_name(_perm) + " precise=" + string(location_is_precise())
                + " heading=" + string(location_heading_is_supported()));
            saved.real_rv = location_get_last_known(counter("real"));
        },
        function() { return count("real") >= 1; },
        function()
        {
            equal("real get_last_known calls back once", count("real"), 1);
            var _d = got("real");
            if (!is_undefined(_d))
            {
                check("real get_last_known answer", true, (_d.success ? "a position, +-" + string_format(_d.accuracy, 1, 0) + " m from " + _d.provider : gl_error_name(_d.error) + ": " + _d.message));
                if (saved.real_rv != LocationError.Ok) error_is("  ...its error matches the return value", _d.error, saved.real_rv);
            }
        }, 300, 20000),

        // --- simulation ---------------------------------------------------------------------------------------------
        gl_step("simulation mode", function()
        {
            error_is("set_simulation(true)", location_set_simulation(true), LocationError.Ok);
            equal("is_simulation", location_is_simulation(), true);
            equal("simulated permission", location_get_permission(), LocationPermission.WhenInUse);
            equal("simulated precise", location_is_precise(), true);
            equal("simulated is_supported", location_is_supported(), true);
            equal("simulated services_enabled", location_services_enabled(), true);
            equal("simulated heading supported", location_heading_is_supported(), true);
            error_is("request_permission returns", location_request_permission(false, counter("perm")), LocationError.Ok);
        },
        function() { return count("perm") >= 1; },
        function()
        {
            equal("permission callback once", count("perm"), 1);
            var _r = got("perm");
            check("permission granted", !is_undefined(_r) && _r.granted && _r.status == LocationPermission.WhenInUse && _r.error == LocationError.Ok,
                is_undefined(_r) ? "no answer" : gl_permission_name(_r.status) + " " + gl_error_name(_r.error));
        }, 200),

        gl_step("updates", function()
        {
            error_is("start_updates returns", location_start_updates(undefined, counter("upd")), LocationError.Ok);
            equal("is_updating", location_is_updating(), true);
            error_is("simulate London", location_simulate(gl_make_fix(GL_LONDON_LAT, GL_LONDON_LON, 4, 1.5, 270, 35)), LocationError.Ok);
            var _l = location_get_latest();
            near("get_latest right away: latitude", _l.latitude, GL_LONDON_LAT, 0.000000001);
        },
        function() { return count("upd") >= 1; },
        function()
        {
            equal("updates callback once per fix", count("upd"), 1);
            var _d = got("upd");
            if (is_undefined(_d)) { check("update arrived", false, "no update"); return; }
            check("update succeeded", _d.success && _d.error == LocationError.Ok, gl_error_name(_d.error));
            near("update latitude", _d.latitude, GL_LONDON_LAT, 0.000000001);
            near("update longitude", _d.longitude, GL_LONDON_LON, 0.000000001);
            check("update altitude kept", _d.has_altitude && _d.altitude == 35, string(_d.altitude));
            check("update ground speed kept", _d.has_ground_speed && _d.ground_speed == 1.5, string(_d.ground_speed));
            check("update course kept", _d.has_course && _d.course == 270, string(_d.course));
            equal("update is_mock", _d.is_mock, true);
            equal("update provider", _d.provider, "simulated");
            check("update time stamped", _d.timestamp > 1600000000, string(_d.timestamp));
        }, 200),

        gl_step("get_current times out", function()
        {
            var _o = new LocationOptions();
            _o.timeout_ms = 300;
            saved.timeout_start = current_time;
            error_is("get_current returns", location_get_current(_o, counter("cur_to")), LocationError.Ok);
        },
        function() { return count("cur_to") >= 1; },
        function()
        {
            var _d = got("cur_to");
            check("timeout answer", !is_undefined(_d) && !_d.success && _d.error == LocationError.Timeout,
                is_undefined(_d) ? "no answer" : gl_error_name(_d.error) + ": " + _d.message);
            var _ms = current_time - saved.timeout_start;
            check("timeout after about 300 ms", _ms >= 250 && _ms < 3000, string(_ms) + " ms");
        }, 900, 5000),

        gl_step("get_current takes the next fix", function()
        {
            var _o = new LocationOptions();
            _o.timeout_ms = 5000;
            _o.accuracy = 99; // not a LocationAccuracy: means High
            error_is("get_current returns", location_get_current(_o, counter("cur")), LocationError.Ok);
            location_simulate(gl_make_fix(GL_PARIS_LAT, GL_PARIS_LON));
        },
        function() { return count("cur") >= 1; },
        function()
        {
            var _d = got("cur");
            check("current position is the next fix", !is_undefined(_d) && _d.success && abs(_d.latitude - GL_PARIS_LAT) <= 0.000000001,
                is_undefined(_d) ? "no answer" : gl_error_name(_d.error) + " " + string(_d.latitude));
            equal("the updates got it too", count("upd"), 2);
        }, 200),

        gl_step("max_age and last known", function()
        {
            var _o = new LocationOptions();
            _o.max_age_ms = 60000;
            location_get_current(_o, counter("cur_age"));
            location_get_last_known(counter("known"));
        },
        function() { return count("cur_age") >= 1 && count("known") >= 1; },
        function()
        {
            var _d = got("cur_age");
            check("max_age answers with the latest", !is_undefined(_d) && _d.success && abs(_d.latitude - GL_PARIS_LAT) <= 0.000000001,
                is_undefined(_d) ? "no answer" : gl_error_name(_d.error));
            _d = got("known");
            check("last known is the latest", !is_undefined(_d) && _d.success && abs(_d.latitude - GL_PARIS_LAT) <= 0.000000001,
                is_undefined(_d) ? "no answer" : gl_error_name(_d.error));
        }, 200),

        gl_step("geofences", function()
        {
            var _cb = gl_test_fence_cb;
            saved.home = location_geofence_add(0, 0, 100, "home", _cb);
            check("geofence_add returns an id", saved.home > 0, string(saved.home));
            equal("geofence_count", location_geofence_count(), 1);
            equal("new geofence state", location_geofence_get_state(saved.home), LocationGeofenceState.Unknown);
            location_simulate(gl_make_fix(0, 0.002));    // 222 m away
            equal("first fix outside: Outside", location_geofence_get_state(saved.home), LocationGeofenceState.Outside);
            location_simulate(gl_make_fix(0, 0.0005));   // 55.6 m away
            equal("then inside: Inside", location_geofence_get_state(saved.home), LocationGeofenceState.Inside);
            location_simulate(gl_make_fix(0, 0.002));
            equal("then outside: Outside", location_geofence_get_state(saved.home), LocationGeofenceState.Outside);
            saved.spot = location_geofence_add(0, 0.0005, 30, "spot", _cb);
            location_simulate(gl_make_fix(0, 0.0005));   // first fix inside "spot": Enter
        },
        function() { return array_length(global.gl_test_fence_events) >= 4; },
        function()
        {
            var _want = [["home", 1], ["home", 2], ["home", 1], ["spot", 1]];
            equal("geofence events", array_length(global.gl_test_fence_events), 4);
            var _text = "";
            for (var _i = 0; _i < array_length(global.gl_test_fence_events); _i++)
                _text += global.gl_test_fence_events[_i].name + ((global.gl_test_fence_events[_i].transition == 1) ? " enter, " : " exit, ");
            var _ok = array_length(global.gl_test_fence_events) == 4;
            for (var _i = 0; _ok && _i < 4; _i++)
                _ok = global.gl_test_fence_events[_i].name == _want[_i][0] && global.gl_test_fence_events[_i].transition == _want[_i][1];
            check("geofence events in order: home enter, home exit, home enter, spot enter", _ok, _text);
            if (array_length(global.gl_test_fence_events) > 0)
            {
                var _e = global.gl_test_fence_events[0];
                near("enter distance (m)", _e.distance, 55.5975, 0.001);
                equal("event geofence id", _e.geofence, saved.home);
                near("event longitude", _e.longitude, 0.0005, 0.000000000001);
            }
            error_is("geofence_remove", location_geofence_remove(saved.home), LocationError.Ok);
            equal("count after remove", location_geofence_count(), 1);
            error_is("removed id is gone", location_geofence_get_state(saved.home), LocationError.InvalidHandle);
            location_geofence_clear();
            equal("count after clear", location_geofence_count(), 0);
        }, 300),

        gl_step("heading", function()
        {
            error_is("start_heading returns", location_start_heading(5, counter("head")), LocationError.Ok);
            location_simulate_heading(370, 380);
            error_is("start_heading(-1) returns", location_start_heading(-1, counter("head_bad")), LocationError.InvalidArgument);
        },
        function() { return count("head") >= 1 && count("head_bad") >= 1; },
        function()
        {
            var _h = got("head");
            check("heading 370 reads 10", !is_undefined(_h) && _h.success && abs(_h.magnetic_heading - 10) <= 0.000000001,
                is_undefined(_h) ? "no answer" : string(_h.magnetic_heading));
            check("true heading 380 reads 20", !is_undefined(_h) && abs(_h.true_heading - 20) <= 0.000000001, is_undefined(_h) ? "" : string(_h.true_heading));
            var _b = got("head_bad");
            check("start_heading(-1) callback says InvalidArgument", !is_undefined(_b) && !_b.success && _b.error == LocationError.InvalidArgument,
                is_undefined(_b) ? "no answer" : gl_error_name(_b.error));
        }, 200),

        gl_step("stopping", function()
        {
            location_stop_heading();
            location_simulate_heading(90, -1);
            error_is("stop_updates", location_stop_updates(), LocationError.Ok);
            equal("is_updating after stop", location_is_updating(), false);
            saved.upd = count("upd");
            location_simulate(gl_make_fix(1, 1));
        },
        undefined,
        function()
        {
            equal("no heading after stop_heading", count("head"), 1);
            equal("no update after stop_updates", count("upd"), saved.upd);
        }, 400),

        gl_step("shutdown cancels", function()
        {
            var _o = new LocationOptions();
            _o.timeout_ms = 10000;
            location_get_current(_o, counter("cut"));
            location_shutdown();
            equal("simulation off after shutdown", location_is_simulation(), false);
        },
        function() { return count("cut") >= 1; },
        function()
        {
            var _d = got("cut");
            check("pending request gets Cancelled", !is_undefined(_d) && _d.error == LocationError.Cancelled,
                is_undefined(_d) ? "no answer" : gl_error_name(_d.error));
        }, 200),

        gl_step("works again after shutdown", function()
        {
            location_set_simulation(true);
            location_simulate(gl_make_fix(10, 20));
            near("get_latest after restart", location_get_latest().latitude, 10, 0.000000001);
            equal("no geofences after shutdown", location_geofence_count(), 0);
            location_set_simulation(false);
        }),

        gl_step("every callback exactly once", function() {}, undefined, function()
        {
            var _keys = ["real", "perm", "cur_to", "cur", "cur_age", "known", "head_bad", "cut"];
            var _bad = "";
            for (var _i = 0; _i < array_length(_keys); _i++) if (count(_keys[_i]) != 1) _bad += _keys[_i] + "=" + string(count(_keys[_i])) + " ";
            check("one call each: " + string(array_length(_keys)) + " requests", _bad == "", _bad);
        }, 600),
    ];
}

/// The test's callbacks: bound with method({key: "name"}, gl_test_counter_cb), they count calls under that name
function gl_test_counter_cb(_value)
{
    var _k = self.key;
    global.gl_test_hits[$ _k] = (global.gl_test_hits[$ _k] ?? 0) + 1;
    global.gl_test_last[$ _k] = _value;
}

function gl_test_fence_cb(_e)
{
    array_push(global.gl_test_fence_events, _e);
}

// ---------------------------------------------------------------------------------------------------------------------
// Real-phone round (the APK built for the phones: tools/build_android.ps1 -PhoneTest sets GL_PHONE_TEST in its copy).
// The autotest skips the simulated self-test (it passes on every other target), asks for location permission and a person
// answers on the phone.
// Allowed: one real fix, 10 s of updates, a geofence around that fix, the last known position and the compass.
// Refused: the refusal must come back cleanly. The log never holds a coordinate: only yes / no, accuracy, time, provider.
// ---------------------------------------------------------------------------------------------------------------------

#macro GL_PHONE_TEST false
#macro GL_PHONE_PERMISSION_WAIT_S 180

/// Starts the phone round; call gl_phone_step() every frame until it returns true
function gl_phone_start()
{
    global.gl_ph = {
        stage: 0, t0: current_time, failed: 0,
        perm: undefined, cur: undefined, cur_n: 0, cur_ms: 0,
        upd_n: 0, upd_err: undefined, best_acc: -1,
        known: undefined, head_n: 0, head_acc: -1, fence_n: 0, fence_first: 0,
        lines: [], beat: 0
    };
}

/// Logs a line of the phone round and keeps it: the round prints them all again just before "done", because a busy
/// phone's log keeps only the last minutes
function gl_ph_log(_line)
{
    global.gl_autotest_log(_line);
    array_push(global.gl_ph.lines, _line);
}

/// Prints the phone round's lines again, then the result line
function gl_phone_finish(_failed)
{
    var _l = global.gl_ph.lines;
    for (var _i = 0; _i < array_length(_l); _i++) global.gl_autotest_log("again: " + _l[_i]);
    global.gl_autotest_log(_failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({_failed} failed)");
}

function gl_ph_perm_cb(_r) { global.gl_ph.perm = _r; }
function gl_ph_cur_cb(_d) { global.gl_ph.cur = _d; global.gl_ph.cur_n++; global.gl_ph.cur_ms = current_time - global.gl_ph.t0; }
function gl_ph_upd_cb(_d)
{
    if (!_d.success) { global.gl_ph.upd_err = _d.error; return; }
    global.gl_ph.upd_n++;
    if (_d.accuracy >= 0 && (global.gl_ph.best_acc < 0 || _d.accuracy < global.gl_ph.best_acc)) global.gl_ph.best_acc = _d.accuracy;
}
function gl_ph_known_cb(_d) { global.gl_ph.known = _d; }
function gl_ph_head_cb(_h) { if (_h.success) { global.gl_ph.head_n++; global.gl_ph.head_acc = _h.accuracy; } }
function gl_ph_fence_cb(_e) { global.gl_ph.fence_n++; if (global.gl_ph.fence_first == 0) global.gl_ph.fence_first = _e.transition; }

function gl_ph_check(_name, _ok, _detail = "")
{
    if (!_ok) global.gl_ph.failed++;
    gl_ph_log("phone " + (_ok ? "PASS " : "FAIL ") + _name + (_detail == "" ? "" : "  (" + _detail + ")"));
}

/// One frame of the phone round. Returns true when it is over (global.gl_ph.failed counts the failures)
function gl_phone_step()
{
    var _p = global.gl_ph;
    var _s = (current_time - _p.t0) / 1000;
    switch (_p.stage)
    {
        case 0:
            gl_ph_log("phone: permission before: " + gl_permission_name(location_get_permission())
                + ", services enabled: " + string(location_services_enabled()) + ". Asking now: the person answers on the phone");
            var _rv = location_request_permission(false, gl_ph_perm_cb);
            if (_rv != LocationError.Ok && _rv != LocationError.Busy) gl_ph_check("request_permission returns", false, gl_error_name(_rv));
            _p.stage = 1;
            break;

        case 1:
            if (is_undefined(_p.perm))
            {
                if (_s >= _p.beat + 15) { _p.beat += 15; global.gl_autotest_log("phone: waiting for the answer, " + string(_p.beat) + " s, permission now " + gl_permission_name(location_get_permission())); }
                if (_s > GL_PHONE_PERMISSION_WAIT_S) { gl_ph_check("permission answered in time", false, "no answer in " + string(GL_PHONE_PERMISSION_WAIT_S) + " s"); return true; }
                break;
            }
            gl_ph_log($"phone: permission answer after {string_format(_s, 1, 1)} s: granted={_p.perm.granted} status={gl_permission_name(_p.perm.status)} precise={_p.perm.precise} error={gl_error_name(_p.perm.error)}");
            gl_ph_check("permission status matches granted", _p.perm.granted == (_p.perm.status == LocationPermission.WhenInUse || _p.perm.status == LocationPermission.Always));
            gl_ph_check("location_get_permission agrees", location_get_permission() == _p.perm.status, gl_permission_name(location_get_permission()));
            _p.t0 = current_time;
            var _o = new LocationOptions();
            _o.accuracy = LocationAccuracy.High;
            _o.timeout_ms = 60000;
            location_get_current(_o, gl_ph_cur_cb);
            _p.stage = _p.perm.granted ? 2 : 10;
            break;

        case 2: // allowed: one real fix
            if (is_undefined(_p.cur) && _s < 65) break;
            gl_ph_check("get_current answers once", _p.cur_n == 1, "got " + string(_p.cur_n));
            if (!is_undefined(_p.cur) && _p.cur.success)
                gl_ph_log($"phone: get_current fix=yes accuracy={string_format(_p.cur.accuracy, 1, 1)} m time={string_format(_p.cur_ms / 1000, 1, 1)} s provider={_p.cur.provider} mock={_p.cur.is_mock} altitude={_p.cur.has_altitude}");
            else
                gl_ph_log("phone: get_current fix=no " + (is_undefined(_p.cur) ? "(no answer)" : gl_error_name(_p.cur.error) + ": " + _p.cur.message));
            gl_ph_check("real fix", !is_undefined(_p.cur) && _p.cur.success);
            gl_ph_check("precise answer gives a precise fix", is_undefined(_p.cur) || !_p.cur.success || !_p.perm.precise || _p.cur.accuracy < 500,
                is_undefined(_p.cur) ? "" : string_format(_p.cur.accuracy, 1, 1) + " m");
            var _u = new LocationOptions();
            _u.accuracy = LocationAccuracy.High;
            _u.interval_ms = 1000;
            gl_ph_check("start_updates", location_start_updates(_u, gl_ph_upd_cb) == LocationError.Ok);
            if (!is_undefined(_p.cur) && _p.cur.success)
                gl_ph_check("geofence around the fix", location_geofence_add(_p.cur.latitude, _p.cur.longitude, max(100, 2 * _p.cur.accuracy), "here", gl_ph_fence_cb) > 0);
            location_get_last_known(gl_ph_known_cb);
            if (location_heading_is_supported()) location_start_heading(5, gl_ph_head_cb);
            _p.t0 = current_time;
            _p.stage = 3;
            break;

        case 3: // 10 s of updates, compass and the geofence
            if (_s < 10) break;
            location_stop_updates();
            location_stop_heading();
            location_geofence_clear();
            gl_ph_log($"phone: updates={_p.upd_n} in 10 s, best accuracy={string_format(_p.best_acc, 1, 1)} m" + (is_undefined(_p.upd_err) ? "" : ", error " + gl_error_name(_p.upd_err)));
            gl_ph_check("updates arrive", _p.upd_n >= 1, string(_p.upd_n));
            gl_ph_check("last known answers", !is_undefined(_p.known) && _p.known.success,
                is_undefined(_p.known) ? "no answer" : (_p.known.success ? "accuracy " + string_format(_p.known.accuracy, 1, 1) + " m" : gl_error_name(_p.known.error)));
            gl_ph_check("geofence Enter for the fence around the player", _p.fence_n >= 1 && _p.fence_first == LocationGeofenceTransition.Enter,
                "events " + string(_p.fence_n));
            if (location_heading_is_supported())
                gl_ph_check("compass readings", _p.head_n >= 1, string(_p.head_n) + " readings, accuracy " + string_format(_p.head_acc, 1, 1));
            else gl_ph_log("phone: no compass on this device");
            return true;

        case 10: // refused: get_current must fail cleanly, once
            if (is_undefined(_p.cur) && _s < 10) break;
            gl_ph_check("refused: get_current answers once", _p.cur_n == 1, "got " + string(_p.cur_n));
            gl_ph_check("refused: get_current says PermissionDenied", !is_undefined(_p.cur) && !_p.cur.success && _p.cur.error == LocationError.PermissionDenied,
                is_undefined(_p.cur) ? "no answer" : gl_error_name(_p.cur.error));
            return true;
    }
    return false;
}
