// The map: 1 metre = `scale` pixels, centred on the newest position (or the simulation's start point)
scale = 2;
map_x = 24; map_y = 76; map_w = 820; map_h = 570;

/// screen point -> [latitude, longitude]
to_world = function(_px, _py)
{
    var _c = centre();
    var _east = (_px - (map_x + map_w / 2)) / scale, _north = -(_py - (map_y + map_h / 2)) / scale;
    var _p = location_destination(_c[0], _c[1], (darctan2(_east, _north) + 360) mod 360, point_distance(0, 0, _east, _north));
    return [_p.latitude, _p.longitude];
};
/// [latitude, longitude] -> screen point
to_screen = function(_lat, _lon)
{
    var _c = centre();
    var _d = location_distance(_c[0], _c[1], _lat, _lon) * scale, _b = location_bearing(_c[0], _c[1], _lat, _lon);
    return [map_x + map_w / 2 + _d * dsin(_b), map_y + map_h / 2 - _d * dcos(_b)];
};
centre = function()
{
    if (!is_undefined(global.gl_fix)) return [global.gl_fix.latitude, global.gl_fix.longitude];
    return [GL_SIM_LAT, GL_SIM_LON];
};
