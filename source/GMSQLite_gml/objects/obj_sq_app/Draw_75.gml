/// @desc Pictures for the autotest: after the GUI is drawn
if (shot != "")
{
    show_debug_message($"SQ: shot {shot} .");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmsqlite_autotest_{shot}.png");
    shot = "";
}
