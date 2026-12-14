var _w = display_get_gui_width();
gl_ui_text(_w / 2, 60, "GMLocation", GL_COL_ACCENT, fa_center);
gl_ui_text(_w / 2, 88, global.gl_ok ? location_get_version() : "GMLocation is not running: see the message below", GL_COL_DIM, fa_center);
gl_ui_text(_w / 2, 112, "GPS / device location for GameMaker: positions, permission, heading, geofences and distance helpers.", GL_COL_TEXT, fa_center);

var _y = 170;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (gl_ui_button(_w / 2 - 330, _y, 280, 52, string(_i + 1) + ".  " + _p[0]) && global.gl_ok) room_goto(_p[1]);
    draw_set_colour(GL_COL_DIM);
    draw_text_ext(_w / 2 - 30, _y + 4, _p[2], 20, 600);
    _y += 76;
}
gl_ui_text(_w / 2, _y + 20, "No GPS here? Turn on simulation mode (Live position page): the extension then takes positions from location_simulate().", GL_COL_DIM, fa_center);
gl_ui_text(_w / 2, _y + 44, "ESC quits.", GL_COL_DIM, fa_center);
