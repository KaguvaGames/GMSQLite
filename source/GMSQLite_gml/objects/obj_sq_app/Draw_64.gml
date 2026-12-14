draw_clear(#18202a);
if (scene != undefined) scene.draw();
demo_box(0, 0, DEMO_W, 88, #18202a);
for (var _i = 0; _i < 5; _i++)
{
    var _w = DEMO_W / 5, _x = _i * _w;
    demo_box(_x + 2, 4, _w - 4, 36, _i == page ? #2f6f8f : #26313d);
    demo_text(_x + 14, 13, names[_i]);
}
if (!sqlite_is_ready()) { demo_text(24, 60, "loading..."); exit; }
if (scene != undefined) demo_text(24, 56, scene.title, #c9d6e2);
if (page == 3)
{
    var _t = global.qt, _n = array_length(_t.lines);
    demo_text(24, 52, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? #81b29a : #e07a5f, 1.4);
    for (var _i = max(0, _n - 27); _i < _n; _i++) demo_text(24, 96 + (_i - max(0, _n - 27)) * 22, _t.lines[_i], #c9d6e2);
}
if (page == 4) { demo_text(24, 52, "A database and what games do without one", c_white, 1.4); bench.draw(); }
