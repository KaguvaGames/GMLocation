if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_gl_menu) room_goto(rm_gl_menu);
    else game_end();
}

if (global.gl_ok)
{
    gl_walk_step();
    if (global.gl_tracking) global.gl_track_time += delta_time / 1000000;
}

if (autotest && autotest_phone)
{
    if (!gl_phone_step()) exit;
    autotest_phone = false;
    autotest_failed += global.gl_ph.failed;
    gl_phone_finish(autotest_failed);
    game_end();
    exit;
}
if (!autotest || autotest_index >= array_length(autotest_rooms)) exit; // game_end doesn't close a game on iOS: the steps go on
autotest_frames++;
if (autotest_index < 0)
{
    if (!global.gl_ok) { global.gl_autotest_log("done RESULT=FAIL (GMLocation is not available)"); game_end(); exit; }
    if (global.gl_phone_test)
    {
        // the real-phone APK runs only what needs the phone and a person (the self-test passes on every other target)
        autotest_index = array_length(autotest_rooms);
        room_goto(rm_gl_live);
        gl_phone_start();
        autotest_phone = true;
        exit;
    }
    autotest_index = 0;
    autotest_frames = 0;
    room_goto(autotest_rooms[0]);
    exit;
}
var _r = autotest_rooms[autotest_index];
if (room != _r) exit;
var _tests = (_r == rm_gl_tests);
var _ready = _tests ? ((instance_exists(obj_gl_tests) && obj_gl_tests.runner.finished) || autotest_frames > 60 * 120) : autotest_frames >= 100;
if (!_ready) exit;

var _name = room_get_name(room);
screen_save(game_save_id + "gmlocation_autotest_" + _name + ".png");
if (_tests)
{
    var _runner = obj_gl_tests.runner;
    if (!_runner.finished) { autotest_failed++; global.gl_autotest_log("FAIL the self-test did not finish (step " + string(_runner.step_index) + ")"); }
    var _res = _runner.results;
    for (var _i = 0; _i < array_length(_res); _i++) if (!_res[_i].pass) autotest_failed++;
    global.gl_autotest_log($"checks: {_runner.passed()} passed, {array_length(_res) - _runner.passed()} failed, {array_length(_res)} total");
    // the pages are shown with a simulated walk and two geofences
    location_set_simulation(true);
    gl_updates_start();
    global.gl_walk = true;
    global.gl_tracking = true;
    var _a = location_destination(GL_SIM_LAT, GL_SIM_LON, 0, 90);
    gl_fence_add(_a.latitude, _a.longitude, 40);
    var _b = location_destination(GL_SIM_LAT, GL_SIM_LON, 180, 90);
    gl_fence_add(_b.latitude, _b.longitude, 25);
}
else
{
    var _fix = is_undefined(global.gl_fix) ? "none" : gl_coords(global.gl_fix.latitude, global.gl_fix.longitude);
    global.gl_autotest_log("page " + _name + ": fix=" + _fix + " fences=" + string(location_geofence_count())
        + " track=" + string_format(global.gl_track_distance, 1, 1) + " m footer='" + global.gl_message + "'");
}
autotest_index++;
autotest_frames = 0;
if (autotest_index < array_length(autotest_rooms)) room_goto(autotest_rooms[autotest_index]);
else
{
    if (array_length(global.gl_fence_log) == 0) { autotest_failed++; global.gl_autotest_log("FAIL the simulated walk crossed no geofence"); }
    else global.gl_autotest_log("geofence log: " + string(global.gl_fence_log));
    location_set_simulation(false);
    if (global.gl_phone_test)
    {
        // the real-phone round: the simulated walk stops first, so nothing simulated reaches it
        global.gl_walk = false;
        global.gl_tracking = false;
        gl_updates_stop();
        location_geofence_clear();
        global.gl_fences = [];
        room_goto(rm_gl_live);
        gl_phone_start();
        autotest_phone = true;
        exit;
    }
    global.gl_autotest_log(autotest_failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({autotest_failed} failed)");
    game_end();
}
