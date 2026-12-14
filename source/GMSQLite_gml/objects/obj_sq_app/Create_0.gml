/// The demo's controller: shows one page at a time, and runs the autotest
names = ["F1 Items", "F2 Scores", "F3 Map", "F4 Tests", "F5 Benchmark"];
page = -1;
scene = undefined;
bench = undefined;
draw_set_font(-1);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);
surface_resize(application_surface, DEMO_W, DEMO_H);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page == 0) scene = new DemoShop();
    else if (_page == 1) scene = new DemoScores();
    else if (_page == 2) scene = new DemoMap();
    else if (_page == 3) { if (!variable_global_exists("qt") || global.qt.done) qt_start(); }
    else if (bench == undefined || bench.done) bench = new SqliteBench();
};

// Unattended run: GMSQLITE_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser: tests, pictures of the pages, the
// benchmark, then the log file, and the game ends.
// GMSQLITE_KILL=write (or ?kill=write) writes until somebody kills the game, GMSQLITE_KILL=check looks at what is left
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMSQLITE_AUTOTEST") != "");
kill = os_browser == browser_not_a_browser ? environment_get_variable("GMSQLITE_KILL") : "";
for (var _i = 0; _i <= parameter_count(); _i++)
{
    if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
    if (string_pos("kill=write", parameter_string(_i)) > 0) kill = "write";
    if (string_pos("kill=check", parameter_string(_i)) > 0) kill = "check";
}
order = [3, 0, 1, 2, 4];
turn = -1;
shot = "";
hold = false;
frames = 0;
demo_good = false;
started = false;
if (autotest || kill != "") exception_unhandled_handler(function(_e)
{
    show_debug_message($"SQ: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmsqlite_autotest_log.txt");
        if (variable_global_exists("qt")) for (var _i = 0; _i < array_length(global.qt.lines); _i++) file_text_write_string(_f, global.qt.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
