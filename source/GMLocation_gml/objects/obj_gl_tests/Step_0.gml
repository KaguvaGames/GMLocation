runner.tick();
if (runner.finished && !logged)
{
    logged = true;
    // the test ended with location_shutdown(): the demo's updates, compass and geofences are gone
    global.gl_updating = false;
    global.gl_heading_on = false;
    global.gl_fences = [];
    global.gl_walk = false;
    var _n = array_length(runner.results);
    show_debug_message("[GMLocation test] done: " + string(runner.passed()) + " / " + string(_n) + " passed RESULT=" + ((runner.passed() == _n) ? "PASS" : "FAIL"));
}
if (mouse_wheel_down()) scroll = min(scroll + 3, max(0, array_length(runner.results) - 26));
if (mouse_wheel_up()) scroll = max(scroll - 3, 0);
if (keyboard_check_pressed(ord("R")) && runner.finished) event_perform(ev_create, 0);
