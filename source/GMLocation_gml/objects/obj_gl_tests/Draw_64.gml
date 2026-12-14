gl_draw_header("Self-test", "Every check of scr_gl_demo_checks (failures first). Most run in simulation mode. R runs it again, the wheel scrolls.");
var _results = runner.results;
var _n = array_length(_results), _passed = runner.passed();
if (!runner.finished) gl_ui_text(24, 66, "running: " + runner.steps[max(0, runner.step_index)].name + "...  (" + string(_passed) + " / " + string(_n) + " so far)", GL_COL_WARN);
else gl_ui_text(24, 66, string(_passed) + " / " + string(_n) + " passed", (_passed == _n) ? GL_COL_OK : GL_COL_BAD);

// failures first, then the rest
var _list = [];
for (var _i = 0; _i < _n; _i++) if (!_results[_i].pass) array_push(_list, _results[_i]);
for (var _i = 0; _i < _n; _i++) if (_results[_i].pass) array_push(_list, _results[_i]);

var _col_w = 616, _per_col = 26;
for (var _i = scroll; _i < min(array_length(_list), scroll + _per_col * 2); _i++)
{
    var _k = _i - scroll;
    var _x = 24 + (_k div _per_col) * (_col_w + 16);
    var _y = 96 + (_k mod _per_col) * 22;
    var _c = _list[_i];
    gl_ui_text(_x, _y, _c.pass ? "PASS" : "FAIL", _c.pass ? GL_COL_OK : GL_COL_BAD);
    var _t = _c.name;
    if (!_c.pass || string_pos("real", _c.name) > 0 || string_pos("answer", _c.name) > 0) _t += "   " + _c.detail;
    gl_ui_text(_x + 56, _y, string_copy(_t, 1, 76), _c.pass ? GL_COL_TEXT : GL_COL_BAD);
}
