gl_draw_header("Live position", "Ask for permission, read one position or start updates. Simulation mode feeds fake positions (no GPS needed).");

// --- actions ---
var _x = 24, _y = 76, _bw = 300, _bh = 38, _gap = 46;
if (gl_ui_button(_x, _y, _bw, _bh, "Ask permission (while in use)")) location_request_permission(false, gl_on_permission);
_y += _gap;
if (gl_ui_button(_x, _y, _bw, _bh, "Ask permission (always)")) location_request_permission(true, gl_on_permission);
_y += _gap;
if (gl_ui_button(_x, _y, _bw, _bh, "Get current position"))
{
    var _o = new LocationOptions();
    _o.accuracy = LocationAccuracy.High;
    _o.timeout_ms = 20000;
    global.gl_single = "waiting...";
    location_get_current(_o, gl_on_single);
}
_y += _gap;
if (gl_ui_button(_x, _y, _bw, _bh, "Last known position"))
{
    global.gl_single = "waiting...";
    location_get_last_known(gl_on_single);
}
_y += _gap;
if (gl_ui_button(_x, _y, _bw, _bh, global.gl_updating ? "Stop updates" : "Start updates", global.gl_updating))
{
    if (global.gl_updating) gl_updates_stop(); else gl_updates_start();
}
_y += _gap;
if (gl_ui_button(_x, _y, _bw, _bh, global.gl_heading_on ? "Stop compass" : "Start compass", global.gl_heading_on))
{
    if (global.gl_heading_on) { location_stop_heading(); global.gl_heading_on = false; }
    else if (location_start_heading(1, gl_on_heading) == LocationError.Ok) global.gl_heading_on = true;
}
_y += _gap;
var _sim = location_is_simulation();
if (gl_ui_button(_x, _y, _bw, _bh, _sim ? "Simulation: ON" : "Simulation: off", _sim))
{
    location_set_simulation(!_sim);
    global.gl_walk = false;
}
_y += _gap;
if (_sim)
{
    if (gl_ui_button(_x, _y, 146, _bh, "Simulate a fix"))
    {
        var _p = location_destination(GL_SIM_LAT, GL_SIM_LON, random(360), random(30));
        location_simulate(gl_make_fix(_p.latitude, _p.longitude, 5 + random(10), random(2), random(360), 10 + random(5)));
    }
    if (gl_ui_button(_x + 154, _y, 146, _bh, "Heading +30")) 
    {
        var _h = is_undefined(global.gl_heading) ? 0 : global.gl_heading.magnetic_heading;
        location_simulate_heading(_h + 30, _h + 31);
    }
}
else if (gl_ui_button(_x, _y, _bw, _bh, "Open location settings"))
{
    var _rv = location_open_settings();
    if (_rv != LocationError.Ok) global.gl_message = "location_open_settings: " + gl_error_name(_rv) + ": " + location_last_error();
}

// --- state ---
var _cx = 360;
gl_ui_panel(_cx, 76, 560, 200);
gl_ui_rows(_cx + 14, 86, [
    ["supported", location_is_supported() ? "yes" : "no"],
    ["services enabled", location_services_enabled() ? "yes" : "no"],
    ["permission", gl_permission_name(location_get_permission()) + (location_is_precise() ? "  (precise)" : "")],
    ["updates", location_is_updating() ? "running" : "stopped"],
    ["compass", location_heading_is_supported() ? (global.gl_heading_on ? "running" : "available") : "none on this device"],
    ["geofences", string(location_geofence_count())],
    ["last request", global.gl_single],
    ["last error", location_last_error()],
], 170, 22, 370);

gl_ui_panel(_cx, 290, 560, 186);
gl_ui_text(_cx + 14, 296, "Newest position", GL_COL_ACCENT);
gl_ui_rows(_cx + 14, 322, gl_fix_rows(global.gl_fix), 170, 22, 370);

// --- compass ---
var _hd = global.gl_heading;
gl_draw_compass(1090, 190, 110, is_undefined(_hd) ? undefined : _hd.magnetic_heading);
gl_ui_rows(960, 320, is_undefined(_hd) ? [["heading", "none yet"]] : [
    ["magnetic", string_format(_hd.magnetic_heading, 1, 1) + " deg"],
    ["true", (_hd.true_heading >= 0) ? string_format(_hd.true_heading, 1, 1) + " deg" : "unknown"],
    ["accuracy", (_hd.accuracy >= 0) ? "+-" + string_format(_hd.accuracy, 1, 0) + " deg" : "unknown"],
], 100);
