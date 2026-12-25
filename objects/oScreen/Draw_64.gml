/// @description NEW

//pSurf
//darkSurf
//screen

//MJD
//display_set_gui_size(view_wview[0],view_hview[0])

// debug: hudFallbackActive resets to false on every fresh room (oGame's own
// Draw GUI is fine for the first-load case, and is actually safer there -
// see oGame/Draw_64.gml) and gets set true the moment a pause/resume happens
// in oScreen/Step_1.gml, which is the one point oGame's Draw GUI is confirmed
// to permanently stop firing
if (not variable_global_exists("hudFallbackLastRoom") or global.hudFallbackLastRoom != room)
{
    global.hudFallbackLastRoom = room;
    hudFallbackActive = false;
}

if (hudFallbackActive and instance_exists(oGame))
{
    var _gw2 = __view_get( e__VW.WView, 0 );
    var _gh2 = __view_get( e__VW.HView, 0 );
    if (display_get_gui_width() != _gw2 or display_get_gui_height() != _gh2)
    {
        display_set_gui_size(_gw2, _gh2);
    }

    with (oDebugItemMenu)
    {
        event_perform(8, 64);
    }

    scrDrawHUD();

    if (global.messageTimer > 0)
    {
        draw_set_font(global.myFontSmall);
        draw_set_color(c_white);
        var _strLen = string_length(global.message)*8;
        var _n = ceil((320 - _strLen) / 2);
        draw_text(_n, 216, string_hash_to_newline(string(global.message)));

        if (not isRoom("rTutorial")) draw_set_color(c_yellow);
        _strLen = string_length(global.message2)*8;
        _n = ceil((320 - _strLen) / 2);
        draw_text(_n, 224, string_hash_to_newline(string(global.message2)));

        global.messageTimer -= 1;
    }
}

if (global.olmecFixHidden)
{
    // debug: scrSkipOlmecIntroNatural() cranks room_speed to blaze through
    // Olmec's automatic BOUNCE->SLAM stretch for real instead of simulating
    // it, but even sped way up it still reads as a jarring blur - cover it
    // with a plain black screen instead. Cleared by oOlmec/Alarm_5.gml the
    // instant control hands off, the same moment room_speed gets restored.
    //
    // debug: don't size this off display_get_gui_width()/height() - on a
    // death retry (room_goto back into the same room), oGame/Draw_64.gml's
    // own comment warns oScreen (persistent) can draw before the GUI size
    // has resynced to the new room, meaning gui_width/height can briefly
    // read stale/wrong here, cropping the rectangle and letting Olmec's
    // real, accelerated stomp show through at the edges or entirely -
    // confirmed by logging: the hidden/room_speed/active state machine
    // itself transitions perfectly cleanly on the retry, so the only thing
    // left that could leak the visual is the rectangle not actually
    // covering the real screen that specific time. A fixed, deliberately
    // oversized rectangle can't be undersized by a stale GUI/view read
    draw_set_color(c_black);
    draw_rectangle(-10000, -10000, 10000, 10000, false);
}
else if (paused)
{
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    draw_set_alpha(0.75);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);

    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    draw_set_font(global.myFont);
    draw_set_color(c_white);
    draw_text(gw/2, gh/2 - 40, "PAUSED");

    draw_set_font(global.myFontSmall);
    if (isLevel())
    {
        if (global.currLevel < 1) draw_text(gw/2, gh/2 - 16, "TUTORIAL CAVE");
        else if (isRoom("rLoadLevel")) draw_text(gw/2, gh/2 - 16, "LEVEL: " + global.customLevelName + " BY " + global.customLevelAuthor);
        else draw_text(gw/2, gh/2 - 16, "LEVEL " + string(global.currLevel));
        draw_text(gw/2, gh/2 - 8, "MONEY: " + string(global.money));
        draw_text(gw/2, gh/2, "KILLS: " + string(global.kills));
    }

    if (global.gamepadOn) draw_text(gw/2, gh/2 + 24, "START-RESUME   BOMB-RESTART   ROPE-QUIT");
    else draw_text(gw/2, gh/2 + 24, "ESC-RESUME   BOMB-RESTART   ROPE-QUIT");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
else
{
    if (isRoom("rTitle"))
    {
//        draw_set_alpha(oTitle.darkness);
//        draw_set_color(c_black);
//        if (oTitle.darkness > 0) draw_rectangle(0, 0, screen_w, screen_h, false);
        if (oTitle.state == 1)
        {
            draw_set_font(global.myFontSmall);
            draw_set_color(c_white);
            draw_text(88, 48, string_hash_to_newline("DEREK YU PRESENTS"));
        }
//        draw_set_alpha(1);
    }
}

/* */
/*  */
