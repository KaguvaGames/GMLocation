var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
var _in = point_in_rectangle(_mx, _my, map_x, map_y, map_x + map_w, map_y + map_h);
if (_in && mouse_check_button_pressed(mb_left) && !is_undefined(global.gl_fix))
{
    var _w = to_world(_mx, _my);
    gl_fence_add(_w[0], _w[1], 40);
}
if (_in && mouse_check_button_pressed(mb_right))
{
    // the nearest geofence under the mouse
    var _best = -1, _best_d = 1000000;
    for (var _i = 0; _i < array_length(global.gl_fences); _i++)
    {
        var _f = global.gl_fences[_i];
        var _s = to_screen(_f.latitude, _f.longitude);
        var _d = point_distance(_mx, _my, _s[0], _s[1]);
        if (_d < _f.radius * scale && _d < _best_d) { _best = _i; _best_d = _d; }
    }
    if (_best >= 0) gl_fence_remove(_best);
}
// arrow keys walk 5 m in simulation mode
if (location_is_simulation())
{
    var _e = (keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left)) * 5;
    var _n = (keyboard_check_pressed(vk_up) - keyboard_check_pressed(vk_down)) * 5;
    if (_e != 0 || _n != 0) gl_sim_move(_e, _n);
}
if (mouse_wheel_up()) scale = min(scale * 1.25, 12);
if (mouse_wheel_down()) scale = max(scale / 1.25, 0.25);
