// GMLocation demo: small immediate-mode UI (Draw GUI only) and the demo's shared state and callbacks.

#macro GL_COL_BG       make_colour_rgb(24, 26, 32)
#macro GL_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro GL_COL_BTN      make_colour_rgb(52, 58, 72)
#macro GL_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro GL_COL_ACCENT   make_colour_rgb(90, 200, 160)
#macro GL_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro GL_COL_DIM      make_colour_rgb(140, 146, 160)
#macro GL_COL_OK       make_colour_rgb(110, 220, 120)
#macro GL_COL_BAD      make_colour_rgb(255, 100, 90)
#macro GL_COL_WARN     make_colour_rgb(250, 200, 90)

// Where simulated positions start (Westminster Bridge, London)
#macro GL_SIM_LAT 51.5007
#macro GL_SIM_LON -0.1218

// ---------------------------------------------------------------------------------------------------------------------
// Names
// ---------------------------------------------------------------------------------------------------------------------

/// LocationError value -> its name
function gl_error_name(_code)
{
    switch (_code)
    {
        case LocationError.Ok: return "Ok";
        case LocationError.InvalidArgument: return "InvalidArgument";
        case LocationError.InvalidHandle: return "InvalidHandle";
        case LocationError.PermissionDenied: return "PermissionDenied";
        case LocationError.ServicesDisabled: return "ServicesDisabled";
        case LocationError.Unsupported: return "Unsupported";
        case LocationError.Timeout: return "Timeout";
        case LocationError.Busy: return "Busy";
        case LocationError.Unavailable: return "Unavailable";
        case LocationError.NoActivity: return "NoActivity";
        case LocationError.Cancelled: return "Cancelled";
        case LocationError.Internal: return "Internal";
    }
    return "error " + string(_code);
}

/// LocationPermission value -> its name
function gl_permission_name(_p)
{
    switch (_p)
    {
        case LocationPermission.NotDetermined: return "NotDetermined";
        case LocationPermission.Denied: return "Denied";
        case LocationPermission.Restricted: return "Restricted";
        case LocationPermission.WhenInUse: return "WhenInUse";
        case LocationPermission.Always: return "Always";
    }
    return string(_p);
}

/// A complete LocationData for location_simulate (every field must be set)
function gl_make_fix(_lat, _lon, _accuracy = 5, _ground_speed = -1, _course = -1, _altitude = undefined)
{
    var _d = new LocationData();
    _d.success = true;
    _d.error = LocationError.Ok;
    _d.message = "";
    _d.latitude = _lat;
    _d.longitude = _lon;
    _d.accuracy = _accuracy;
    _d.has_altitude = !is_undefined(_altitude);
    _d.altitude = _d.has_altitude ? _altitude : 0;
    _d.altitude_accuracy = _d.has_altitude ? 3 : -1;
    _d.has_ground_speed = _ground_speed >= 0;
    _d.ground_speed = max(_ground_speed, 0);
    _d.ground_speed_accuracy = -1;
    _d.has_course = _course >= 0;
    _d.course = max(_course, 0);
    _d.course_accuracy = -1;
    _d.timestamp = 0; // 0: the extension stamps it
    _d.is_mock = true;
    _d.provider = "";
    return _d;
}

/// "51.500700, -0.121800"
function gl_coords(_lat, _lon)
{
    return string_format(_lat, 1, 6) + ", " + string_format(_lon, 1, 6);
}

/// Seconds since a Unix time stamp, as text
function gl_age(_timestamp)
{
    var _now = (date_current_datetime() - date_create_datetime(1970, 1, 1, 0, 0, 0)) * 86400;
    var _a = max(0, _now - _timestamp);
    return (_a < 100) ? string_format(_a, 1, 1) + " s ago" : string(floor(_a)) + " s ago";
}

// ---------------------------------------------------------------------------------------------------------------------
// The demo's position, heading and geofences (global functions: callbacks must outlive the rooms)
// ---------------------------------------------------------------------------------------------------------------------

function gl_state_init()
{
    global.gl_message = "";        // the footer's last message
    global.gl_fix = undefined;     // the newest LocationData that succeeded (updates, single requests, last known)
    global.gl_single = "";         // what the last single request answered
    global.gl_heading = undefined; // the newest LocationHeading
    global.gl_updating = false;
    global.gl_heading_on = false;
    global.gl_fences = [];         // {fence, latitude, longitude, radius, name}
    global.gl_fence_log = [];      // newest first
    global.gl_tracking = false;
    global.gl_track = [];          // [latitude, longitude] points
    global.gl_track_distance = 0;
    global.gl_track_time = 0;      // seconds tracked
    global.gl_walk = false;        // simulated walk (needs simulation mode)
    global.gl_walk_angle = 0;
    global.gl_walk_timer = 0;
}

/// The updates callback: keeps the newest fix and feeds the tracker
function gl_on_update(_d)
{
    if (!_d.success)
    {
        global.gl_message = "updates: " + gl_error_name(_d.error) + ": " + _d.message;
        if (!location_is_updating()) global.gl_updating = false;
        return;
    }
    gl_take_fix(_d);
    if (global.gl_tracking)
    {
        var _n = array_length(global.gl_track);
        if (_n > 0)
        {
            var _p = global.gl_track[_n - 1];
            var _step = location_distance(_p[0], _p[1], _d.latitude, _d.longitude);
            // ignore jitter smaller than the fix's own uncertainty
            if (_step < max(1, _d.accuracy * 0.5)) return;
            global.gl_track_distance += _step;
        }
        array_push(global.gl_track, [_d.latitude, _d.longitude]);
        if (array_length(global.gl_track) > 4000) array_delete(global.gl_track, 0, 1);
    }
}

/// Callback of location_get_current / location_get_last_known
function gl_on_single(_d)
{
    if (_d.success)
    {
        global.gl_single = "position " + gl_coords(_d.latitude, _d.longitude) + " (" + _d.provider + ")";
        gl_take_fix(_d);
    }
    else global.gl_single = gl_error_name(_d.error) + ": " + _d.message;
}

function gl_take_fix(_d)
{
    if (is_undefined(global.gl_fix) || _d.timestamp >= global.gl_fix.timestamp) global.gl_fix = _d;
}

function gl_on_permission(_r)
{
    global.gl_message = "permission: " + gl_permission_name(_r.status) + (_r.granted ? (_r.precise ? " (precise)" : " (approximate)") : "")
        + ((_r.error != LocationError.Ok) ? "  " + gl_error_name(_r.error) + ": " + _r.message : "");
}

function gl_on_heading(_h)
{
    if (!_h.success)
    {
        global.gl_message = "heading: " + gl_error_name(_h.error) + ": " + _h.message;
        global.gl_heading_on = false;
        return;
    }
    global.gl_heading = _h;
}

function gl_on_fence(_e)
{
    var _t = ((_e.transition == LocationGeofenceTransition.Enter) ? "ENTER " : "EXIT  ") + _e.name
        + "  (" + string_format(_e.distance, 1, 1) + " m from the centre)";
    array_insert(global.gl_fence_log, 0, _t);
    if (array_length(global.gl_fence_log) > 12) array_resize(global.gl_fence_log, 12);
}

/// Starts the demo's position updates (once)
function gl_updates_start()
{
    if (global.gl_updating) return;
    var _o = new LocationOptions();
    _o.accuracy = LocationAccuracy.High;
    _o.interval_ms = 1000;
    var _rv = location_start_updates(_o, gl_on_update);
    if (_rv == LocationError.Ok) global.gl_updating = true;
    else global.gl_message = "location_start_updates: " + gl_error_name(_rv) + ": " + location_last_error();
}

function gl_updates_stop()
{
    location_stop_updates();
    global.gl_updating = false;
}

/// Adds a geofence that the demo lists
function gl_fence_add(_lat, _lon, _radius)
{
    var _name = "fence " + string(array_length(global.gl_fences) + 1);
    var _id = location_geofence_add(_lat, _lon, _radius, _name, gl_on_fence);
    if (_id < 0) { global.gl_message = "location_geofence_add: " + gl_error_name(_id) + ": " + location_last_error(); return; }
    array_push(global.gl_fences, {fence: _id, latitude: _lat, longitude: _lon, radius: _radius, name: _name});
}

function gl_fence_remove(_index)
{
    location_geofence_remove(global.gl_fences[_index].fence);
    array_delete(global.gl_fences, _index, 1);
}

/// One step of the simulated walk: a 90 m circle around GL_SIM_LAT/LON at walking pace, a fix every half second
function gl_walk_step()
{
    if (!global.gl_walk || !location_is_simulation()) return;
    global.gl_walk_timer -= delta_time / 1000000;
    if (global.gl_walk_timer > 0) return;
    global.gl_walk_timer = 0.5;
    var _speed = 1.4, _radius = 90;
    global.gl_walk_angle += (_speed * 0.5 / _radius) * 180 / pi; // degrees around the circle per fix
    var _p = location_destination(GL_SIM_LAT, GL_SIM_LON, global.gl_walk_angle, _radius);
    location_simulate(gl_make_fix(_p.latitude, _p.longitude, 4, _speed, (global.gl_walk_angle + 90) mod 360, 12));
}

/// Moves the simulated position by metres (arrow keys on the geofence page)
function gl_sim_move(_east, _north)
{
    var _lat = GL_SIM_LAT, _lon = GL_SIM_LON;
    if (!is_undefined(global.gl_fix)) { _lat = global.gl_fix.latitude; _lon = global.gl_fix.longitude; }
    var _p = location_destination(_lat, _lon, (darctan2(_east, _north) + 360) mod 360, point_distance(0, 0, _east, _north));
    location_simulate(gl_make_fix(_p.latitude, _p.longitude, 3));
}

// ---------------------------------------------------------------------------------------------------------------------
// Drawing
// ---------------------------------------------------------------------------------------------------------------------

function gl_ui_text(_x, _y, _text, _col = GL_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

function gl_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(GL_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted.
function gl_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? GL_COL_ACCENT : (_hot ? GL_COL_BTN_HOT : GL_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    gl_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : GL_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// Label / value rows; returns the y after the last row. `_rows`: array of [label, value].
function gl_ui_rows(_x, _y, _rows, _label_w = 170, _row_h = 22, _value_w = 10000)
{
    for (var _i = 0; _i < array_length(_rows); _i++)
    {
        var _v = _rows[_i][1];
        var _s = is_string(_v) ? _v : string(_v);
        gl_ui_text(_x, _y, _rows[_i][0], GL_COL_DIM);
        gl_ui_text(_x + _label_w, _y, (_s == "") ? "-" : gl_fit(_s, _value_w), (_s == "") ? GL_COL_DIM : GL_COL_TEXT);
        _y += _row_h;
    }
    return _y;
}

/// Cuts `_s` to fit `_w` pixels, with "..."
function gl_fit(_s, _w)
{
    if (string_width(_s) <= _w) return _s;
    var _n = string_length(_s);
    while (_n > 1 && string_width(string_copy(_s, 1, _n) + "...") > _w) _n--;
    return string_copy(_s, 1, _n) + "...";
}

/// Title and help line, common to every demo page
function gl_draw_header(_title, _help)
{
    gl_ui_text(24, 14, _title, GL_COL_ACCENT);
    gl_ui_text(24, 38, _help, GL_COL_DIM);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = display_get_gui_width() - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        gl_ui_text(_bx + 91, 14, "Back to menu", GL_COL_DIM, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_gl_menu);
    }
    else gl_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", GL_COL_DIM, fa_right);
}

/// The fields of a LocationData as rows for gl_ui_rows()
function gl_fix_rows(_d)
{
    if (is_undefined(_d)) return [["position", "none yet"]];
    return [
        ["position", gl_coords(_d.latitude, _d.longitude)],
        ["accuracy", (_d.accuracy >= 0) ? "+-" + string_format(_d.accuracy, 1, 1) + " m" : "unknown"],
        ["altitude", _d.has_altitude ? string_format(_d.altitude, 1, 1) + " m" + ((_d.altitude_accuracy >= 0) ? "  (+-" + string_format(_d.altitude_accuracy, 1, 1) + " m)" : "") : ""],
        ["speed", _d.has_ground_speed ? string_format(_d.ground_speed, 1, 2) + " m/s  (" + string_format(_d.ground_speed * 3.6, 1, 1) + " km/h)" : ""],
        ["course", _d.has_course ? string_format(_d.course, 1, 1) + " deg" : ""],
        ["time", gl_age(_d.timestamp)],
        ["provider", _d.provider + (_d.is_mock ? "  (mock / simulated)" : "")],
    ];
}

/// A compass rose with a needle pointing at `_heading` degrees (clockwise from north); undefined draws no needle
function gl_draw_compass(_cx, _cy, _r, _heading)
{
    draw_set_colour(GL_COL_PANEL);
    draw_circle(_cx, _cy, _r, false);
    draw_set_colour(GL_COL_DIM);
    draw_circle(_cx, _cy, _r, true);
    var _labels = ["N", "E", "S", "W"];
    for (var _i = 0; _i < 4; _i++)
    {
        var _a = 90 - _i * 90;
        gl_ui_text(_cx + lengthdir_x(_r - 14, _a), _cy + lengthdir_y(_r - 14, _a) - 8, _labels[_i], (_i == 0) ? GL_COL_BAD : GL_COL_DIM, fa_center);
    }
    if (is_undefined(_heading)) return;
    var _d = 90 - _heading;
    draw_set_colour(GL_COL_ACCENT);
    draw_line_width(_cx, _cy, _cx + lengthdir_x(_r - 26, _d), _cy + lengthdir_y(_r - 26, _d), 4);
    draw_circle(_cx, _cy, 5, false);
}
