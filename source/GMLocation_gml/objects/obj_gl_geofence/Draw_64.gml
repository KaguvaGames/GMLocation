gl_draw_header("Geofences", "Click the map to add a 40 m geofence, right-click one to remove it, wheel zooms. Simulation: arrow keys walk 5 m.");

// map
gl_ui_panel(map_x, map_y, map_w, map_h);
draw_set_colour(GL_COL_BTN);
var _grid = 50 * scale; // 50 m grid
var _ox = (map_x + map_w / 2) mod _grid, _oy = (map_y + map_h / 2) mod _grid;
for (var _gx = map_x + _ox; _gx < map_x + map_w; _gx += _grid) draw_line(_gx, map_y, _gx, map_y + map_h);
for (var _gy = map_y + _oy; _gy < map_y + map_h; _gy += _grid) draw_line(map_x, _gy, map_x + map_w, _gy);
gl_ui_text(map_x + 8, map_y + map_h - 24, "grid: 50 m", GL_COL_DIM);

gpu_set_scissor(map_x, map_y, map_w, map_h);
for (var _i = 0; _i < array_length(global.gl_fences); _i++)
{
    var _f = global.gl_fences[_i];
    var _s = to_screen(_f.latitude, _f.longitude);
    var _state = location_geofence_get_state(_f.fence);
    var _col = (_state == LocationGeofenceState.Inside) ? GL_COL_OK : ((_state == LocationGeofenceState.Outside) ? GL_COL_DIM : GL_COL_WARN);
    draw_set_colour(_col);
    draw_set_alpha(0.25);
    draw_circle(_s[0], _s[1], _f.radius * scale, false);
    draw_set_alpha(1);
    draw_circle(_s[0], _s[1], _f.radius * scale, true);
    gl_ui_text(_s[0], _s[1] - 8, _f.name, _col, fa_center);
}
// track of the simulated walk / tracker, then the position with its accuracy
var _n = array_length(global.gl_track);
draw_set_colour(GL_COL_ACCENT);
for (var _i = max(1, _n - 400); _i < _n; _i++)
{
    var _a = to_screen(global.gl_track[_i - 1][0], global.gl_track[_i - 1][1]), _b = to_screen(global.gl_track[_i][0], global.gl_track[_i][1]);
    draw_line(_a[0], _a[1], _b[0], _b[1]);
}
var _fix = global.gl_fix;
if (!is_undefined(_fix))
{
    var _cx = map_x + map_w / 2, _cy = map_y + map_h / 2;
    if (_fix.accuracy > 0)
    {
        draw_set_colour(c_aqua);
        draw_set_alpha(0.15);
        draw_circle(_cx, _cy, _fix.accuracy * scale, false);
        draw_set_alpha(1);
    }
    draw_set_colour(c_white);
    draw_circle(_cx, _cy, 7, false);
    draw_set_colour(c_aqua);
    draw_circle(_cx, _cy, 5, false);
}
gpu_set_scissor(0, 0, display_get_gui_width(), display_get_gui_height());
if (is_undefined(_fix)) gl_ui_text(map_x + map_w / 2, map_y + map_h / 2 - 30, "No position yet: start updates (or simulation) on the Live position page", GL_COL_WARN, fa_center);

// side panel
var _px = map_x + map_w + 16, _pw = display_get_gui_width() - _px - 24;
gl_ui_panel(_px, map_y, _pw, map_h);
var _y = map_y + 10;
gl_ui_text(_px + 12, _y, "Geofences: " + string(location_geofence_count()), GL_COL_ACCENT);
_y += 26;
for (var _i = 0; _i < array_length(global.gl_fences) && _i < 8; _i++)
{
    var _f = global.gl_fences[_i];
    var _st = location_geofence_get_state(_f.fence);
    var _d = is_undefined(_fix) ? "" : "  " + string_format(location_distance(_fix.latitude, _fix.longitude, _f.latitude, _f.longitude), 1, 0) + " m";
    gl_ui_text(_px + 12, _y, _f.name + "  r " + string(_f.radius) + " m  " + ((_st == 1) ? "INSIDE" : ((_st == 2) ? "outside" : "unknown")) + _d,
        (_st == 1) ? GL_COL_OK : GL_COL_TEXT);
    _y += 22;
}
_y += 14;
gl_ui_text(_px + 12, _y, "Events (newest first)", GL_COL_ACCENT);
_y += 26;
for (var _i = 0; _i < array_length(global.gl_fence_log); _i++)
{
    gl_ui_text(_px + 12, _y, global.gl_fence_log[_i], (string_pos("ENTER", global.gl_fence_log[_i]) == 1) ? GL_COL_OK : GL_COL_DIM);
    _y += 22;
}
if (!global.gl_updating && !location_is_simulation())
    gl_ui_text(_px + 12, map_y + map_h - 50, "Geofences are checked on every position:\nstart updates to watch them.", GL_COL_WARN);
