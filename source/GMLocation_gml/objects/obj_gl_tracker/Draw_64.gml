gl_draw_header("Distance tracker", "Start tracking and walk: distance, time and speed from the position updates. The simulated walk needs no GPS.");

var _x = 24, _y = 76, _bw = 300, _bh = 38, _gap = 46;
if (gl_ui_button(_x, _y, _bw, _bh, global.gl_tracking ? "Pause tracking" : "Start tracking", global.gl_tracking))
{
    global.gl_tracking = !global.gl_tracking;
    if (global.gl_tracking) gl_updates_start();
}
_y += _gap;
if (gl_ui_button(_x, _y, _bw, _bh, "Reset"))
{
    global.gl_track = [];
    global.gl_track_distance = 0;
    global.gl_track_time = 0;
}
_y += _gap;
if (gl_ui_button(_x, _y, _bw, _bh, global.gl_walk ? "Simulated walk: ON" : "Simulated walk: off", global.gl_walk))
{
    global.gl_walk = !global.gl_walk;
    if (global.gl_walk)
    {
        location_set_simulation(true);
        gl_updates_start();
        global.gl_tracking = true;
    }
}
_y += _gap + 10;

// numbers
var _t = global.gl_track_time;
var _avg = (_t > 0) ? global.gl_track_distance / _t : 0;
var _fix = global.gl_fix;
var _now = (!is_undefined(_fix) && _fix.has_ground_speed) ? string_format(_fix.ground_speed * 3.6, 1, 1) + " km/h" : "unknown";
gl_ui_panel(_x, _y, _bw, 220);
gl_ui_rows(_x + 14, _y + 12, [
    ["distance", (global.gl_track_distance < 1000) ? string_format(global.gl_track_distance, 1, 1) + " m" : string_format(global.gl_track_distance / 1000, 1, 3) + " km"],
    ["time", string(floor(_t / 60)) + ":" + string_replace(string_format(floor(_t) mod 60, 2, 0), " ", "0")],
    ["average speed", string_format(_avg * 3.6, 1, 1) + " km/h"],
    ["speed now", _now],
    ["course", (!is_undefined(_fix) && _fix.has_course) ? string_format(_fix.course, 1, 0) + " deg" : "unknown"],
    ["points", string(array_length(global.gl_track))],
    ["accuracy", (!is_undefined(_fix) && _fix.accuracy >= 0) ? "+-" + string_format(_fix.accuracy, 1, 1) + " m" : "unknown"],
], 130);
gl_ui_text(_x, _y + 236, "Steps shorter than half the fix's accuracy\nare ignored (GPS jitter is not walking).", GL_COL_DIM);

// the path, scaled to fit
var _mx = 360, _my = 76, _mw = 896, _mh = 570;
gl_ui_panel(_mx, _my, _mw, _mh);
var _n = array_length(global.gl_track);
if (_n < 2) { gl_ui_text(_mx + _mw / 2, _my + _mh / 2, "No path yet", GL_COL_DIM, fa_center); exit; }
var _lat0 = global.gl_track[0][0], _lon0 = global.gl_track[0][1];
var _pts = array_create(_n);
var _minx = 0, _maxx = 0, _miny = 0, _maxy = 0;
for (var _i = 0; _i < _n; _i++)
{
    var _p = global.gl_track[_i];
    var _d = location_distance(_lat0, _lon0, _p[0], _p[1]), _b = location_bearing(_lat0, _lon0, _p[0], _p[1]);
    var _e = _d * dsin(_b), _no = _d * dcos(_b);
    _pts[_i] = [_e, _no];
    _minx = min(_minx, _e); _maxx = max(_maxx, _e); _miny = min(_miny, _no); _maxy = max(_maxy, _no);
}
var _s = min((_mw - 60) / max(_maxx - _minx, 10), (_mh - 60) / max(_maxy - _miny, 10));
var _cx = _mx + _mw / 2 - (_minx + _maxx) / 2 * _s, _cy = _my + _mh / 2 + (_miny + _maxy) / 2 * _s;
draw_set_colour(GL_COL_ACCENT);
for (var _i = 1; _i < _n; _i++)
    draw_line_width(_cx + _pts[_i - 1][0] * _s, _cy - _pts[_i - 1][1] * _s, _cx + _pts[_i][0] * _s, _cy - _pts[_i][1] * _s, 3);
draw_set_colour(GL_COL_OK);
draw_circle(_cx + _pts[0][0] * _s, _cy - _pts[0][1] * _s, 6, false);
draw_set_colour(c_white);
draw_circle(_cx + _pts[_n - 1][0] * _s, _cy - _pts[_n - 1][1] * _s, 6, false);
gl_ui_text(_mx + 10, _my + _mh - 24, "1 m = " + string_format(_s, 1, 2) + " px   (green: start, white: now)", GL_COL_DIM);
