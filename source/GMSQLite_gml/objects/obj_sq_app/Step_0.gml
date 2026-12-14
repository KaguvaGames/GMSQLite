/// @desc Pages and the autotest
if (!sqlite_is_ready()) exit; // a browser loads the stored databases
if (kill == "write") { qt_kill_write(); exit; }
if (kill == "check")
{
    kill = "";
    var _result = qt_kill_check();
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmsqlite_autotest_kill_log.txt");
        file_text_write_string(_f, _result);
        file_text_close(_f);
        game_end();
    }
    exit;
}
if (!started && !autotest) open_page(0);
started = true;
if (!autotest)
{
    for (var _i = 0; _i < 5; _i++) if (keyboard_check_pressed(vk_f1 + _i)) open_page(_i);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 44) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / 5), 0, 4));
}
else
{
    frames++;
    if (turn < 0 && frames < 30) exit; // let the window appear
    var _over = turn < 0 || (page < 3 && frames > 40) || (page == 3 && global.qt.done && frames > 5) || (page == 4 && bench.done);
    if (frames == 5 && page == 0)
    {
        // what a player would do
        keyboard_string = "iron s";
        scene.typed = "iron s";
        scene.search();
        sqlite_exec(scene.save, "DELETE FROM bag");
        sqlite_kv_set(scene.save, "gold", 1000);
        scene.gold = 1000;
        demo_good = array_length(scene.found) > 0 && scene.buy(scene.found[0]) && scene.buy(scene.found[0]) && array_length(scene.bag) == 1 && scene.bag[0].count == 2 && scene.gold == 1000 - 2 * scene.found[0].price;
    }
    if (frames == 5 && page == 1) scene.add(9200);
    if (frames == 40 && page == 1) demo_good = demo_good && scene.waiting == 0 && array_length(scene.rows) == 15 && scene.rows[0].score == 9200;
    if (frames == 40 && page == 1) sqlite_exec(scene.save, "DELETE FROM scores WHERE id > 500");
    if (frames == 40 && page == 2) demo_good = demo_good && array_length(scene.things) > 0;
    if (_over)
    {
        if (turn >= 0)
        {
            if (!hold) { hold = true; shot = ["items", "scores", "map", "tests", "benchmark"][page]; exit; } // one more frame for the picture
            hold = false;
        }
        turn++;
        frames = 0;
        if (turn < array_length(order)) open_page(order[turn]);
        else
        {
            var _t = global.qt, _text = $"{sqlite_get_version()} on os {os_type}, browser {os_browser}\n";
            if (!demo_good) { _t.failed++; array_push(_t.lines, "  FAILED demo pages"); } else _t.passed++;
            var _result = _t.failed == 0 ? "PASS" : "FAIL";
            for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
            for (var _i = 0; _i < array_length(bench.lines); _i++) _text += "BENCH " + bench.lines[_i] + "\n";
            _text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
            show_debug_message($"SQ: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
            autotest = false;
            if (os_browser == browser_not_a_browser)
            {
                var _f = file_text_open_write("gmsqlite_autotest_log.txt");
                file_text_write_string(_f, _text);
                file_text_close(_f);
                game_end();
            }
            exit;
        }
    }
}
if (scene != undefined) scene.step();
if (page == 3) qt_step();
if (page == 4 && !bench.done) bench.step();
