// Runs the self-test (scr_gl_demo_checks); every result also goes to the debug output / browser console
runner = new GlTestRunner(function(_c)
{
    var _line = (_c.pass ? "PASS " : "FAIL ") + _c.name + ((_c.detail != "" && (!_c.pass || string_pos("real", _c.name) > 0 || string_pos("answer", _c.name) > 0)) ? "  (" + _c.detail + ")" : "");
    if (global.gl_autotest) global.gl_autotest_log(_line);
    else show_debug_message("[GMLocation test] " + _line);
});
scroll = 0;
logged = false;
