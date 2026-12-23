/// GMLocation demo app: shared state, footer, simulated walk, autotest. Persistent: lives across every demo room.

gl_state_init();
global.gl_ok = extension_exists("GMLocation");
window_set_caption("GMLocation demo");
if (global.gl_ok) show_debug_message("[GMLocation demo] " + location_get_version());
else global.gl_message = "GMLocation is not available on this platform";

// Unattended run (CI / test machines): GMLOC_AUTOTEST=1 (or the command-line argument -autotest) runs the self-test,
// then shows every page in simulation mode, saves a screenshot of each to the save folder, writes
// gmlocation_autotest_log.txt there and quits. (In a browser, open the self-test page: it logs to the console.)
autotest = environment_get_variable("GMLOC_AUTOTEST") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-autotest") autotest = true;
// The real-phone round: built in (Android APK, -PhoneTest) or GMLOC_PHONETEST=1 (iOS test runs pass environment variables)
global.gl_phone_test = GL_PHONE_TEST || environment_get_variable("GMLOC_PHONETEST") == "1";
if (global.gl_phone_test) autotest = true;
autotest_phone = false;
autotest_rooms = [rm_gl_tests, rm_gl_live, rm_gl_geofence, rm_gl_tracker];
autotest_index = -1;
autotest_frames = 0;
autotest_failed = 0;

/// Appends a line to <save folder>/gmlocation_autotest_log.txt (show_debug_message does not reach -debugoutput)
global.gl_autotest_log = function(_line)
{
    show_debug_message("[GMLocation autotest] " + _line);
    if (os_browser != browser_not_a_browser) return;
    var _f = file_text_open_append(game_save_id + "gmlocation_autotest_log.txt");
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
global.gl_autotest = autotest;
if (autotest)
{
    if (file_exists(game_save_id + "gmlocation_autotest_log.txt")) file_delete(game_save_id + "gmlocation_autotest_log.txt");
    global.gl_autotest_log("start os=" + string(os_type) + " ok=" + string(global.gl_ok) + " " + (global.gl_ok ? location_get_version() : global.gl_message));
    if (!global.gl_ok) autotest_failed++;
}

// An autotest must end with a log line, not a dialog box nobody sees
if (autotest)
{
    exception_unhandled_handler(function(_e)
    {
        global.gl_autotest_log("CRASH " + string(_e.longMessage));
        global.gl_autotest_log("done RESULT=FAIL (crash)");
        return 0;
    });
}
