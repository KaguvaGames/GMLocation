// Footer: version, mode, permission, the last message
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.gl_ok)
{
    var _t = location_get_version() + "  |  permission: " + gl_permission_name(location_get_permission())
        + (location_is_simulation() ? "  |  SIMULATION" : "") + (location_is_updating() ? "  |  updating" : "");
    gl_ui_text(12, _h - 25, _t, location_is_simulation() ? GL_COL_WARN : GL_COL_DIM);
}
if (global.gl_message != "") gl_ui_text(_w - 12, _h - 25, global.gl_message, GL_COL_BAD, fa_right);
