/// @description NEW

// debug: SAVE STATE's on-screen confirmation - also force-drawn from
// oGame/Draw_64.gml now, see scrDrawSaveConfirm()'s own comment for why
// relying on just this instance's Draw GUI wasn't actually reliable enough
scrDrawSaveConfirm();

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

    // debug: SPEED HACK (GAME SPEED mod setting) - room_speed is a per-room
    // property that GameMaker resets to that room's own editor-configured
    // value on EVERY room_goto (even back into the same reused room
    // resource, which is how every level transition/retry/warp works here),
    // silently undoing scrInit()'s one-time startup call. This "did the room
    // just change" check already existed and fires reliably on every
    // transition, so it doubles as the reapply hook instead of touching
    // every room_goto call site in the project individually
    scrApplyGameSpeed();
}

// debug: oDebugItemMenu no longer needs force-drawing here (or anywhere) -
// oScreen/Step_1.gml now keeps it explicitly active through the whole pause
// cycle instead of letting instance_deactivate_all(true) deactivate it, so
// its own natural Draw GUI event just runs every frame on its own, pause or
// not. The force-draw that used to live here (and a second one in the
// paused branch below) via `with (oDebugItemMenu) event_perform(8, 64)`
// never actually worked anyway - a deactivated instance can't be reached
// through `with` at all, confirmed against the GameMaker manual - so this
// was silently a no-op the entire time oDebugItemMenu was still deactivated.
if (hudFallbackActive and instance_exists(oGame))
{
    var _gw2 = __view_get( e__VW.WView, 0 );
    var _gh2 = __view_get( e__VW.HView, 0 );
    if (display_get_gui_width() != _gw2 or display_get_gui_height() != _gh2)
    {
        display_set_gui_size(_gw2, _gh2);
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

    // debug: deliberately oversized, same fix as global.olmecFixHidden's
    // own cover just above - display_get_gui_width()/height() can be stale
    // for a frame right when it's being resized (toggling FULLSCREEN/
    // BORDERLESS, or apparently just sometimes in plain windowed mode too),
    // and drawing the cover at an EXACT (0,0)-(gw,gh) size could then
    // undershoot the real screen for that one frame, leaving a sliver (or
    // the whole thing) uncovered and showing the frozen level at full
    // brightness instead of dimmed (confirmed - tiles visible behind the
    // pause menu). A fixed, deliberately oversized rectangle can't be
    // undersized by a stale GUI read.
    draw_set_alpha(0.75);
    draw_set_color(c_black);
    draw_rectangle(-10000, -10000, 10000, 10000, false);
    draw_set_alpha(1);

    // debug: either settings panel replaces the normal pause info/controls
    // text entirely while open (requested - previously it overlaid a small
    // corner box on top of the full PAUSED/LEVEL/MONEY/TIME text, which read
    // as cluttered). oDebugItemMenu's own Draw GUI draws its own centered
    // GAME SETTINGS/MOD SETTINGS panel (including its own title and "F1/F2 -
    // BACK" hint) directly over this black overlay, so there's nothing left
    // for oScreen itself to draw here in that case.
    if (not oDebugItemMenu.gameSettingsOpen and not oDebugItemMenu.modSettingsOpen)
    {
        // debug: replicate vanilla Spelunky Classic's own pause screen
        // layout (oScreenLast/Draw_0.gml - an unused legacy object kept
        // around from the original source, not actually called anymore,
        // but its exact numbers are the reference for "what pause used to
        // look like") - a left-aligned LEVEL/DEPTH/MONEY/KILLS/TIME/SAVES
        // stat block (with a blank line between DEPTH and MONEY) above a
        // centered PAUSED + controls line, instead of the fully-centered
        // block this drew before. Positions are fractions of the original
        // fixed 320x240 coordinates so this still lines up correctly at
        // any GUI size (gw/gh aren't always 320x240 - see
        // scrApplyScreenScale's isLevel() "expand" case).
        var _sx = gw * (40/320);
        var _sy = gh * (80/240);
        var _lineH = gh * (8/240);

        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_font(global.myFontSmall);
        draw_set_color(c_white);

        if (isLevel())
        {
            if (global.currLevel < 1) draw_text(_sx, _sy, "TUTORIAL CAVE");
            else if (isRoom("rLoadLevel")) draw_text(_sx, _sy, "LEVEL: " + global.customLevelName + " BY " + global.customLevelAuthor);
            else draw_text(_sx, _sy, "LEVEL " + string(global.currLevel));
            _sy += _lineH;

            if (instance_exists(oPlayer1))
            {
                draw_text(_sx, _sy, "DEPTH: " + string(174.8*(global.currLevel-1)+(oPlayer1.y+8)*0.34) + " FEET");
            }
            _sy += _lineH * 2; // blank line, matches vanilla

            draw_text(_sx, _sy, "MONEY: " + string(global.money)); _sy += _lineH;
            draw_text(_sx, _sy, "KILLS: " + string(global.kills)); _sy += _lineH;

            // debug: TIME is PER-LEVEL time (global.xtime, reset each level)
            // over TOTAL run time (global.time), matching vanilla - not a
            // single time value like this used to show
            var _s = floor(global.xtime / 1000);
            var _m = 0;
            while (_s > 59)
            {
                _s -= 60;
                _m += 1;
            }
            var _str = (_s < 10) ? ("0" + string(_s)) : string(_s);

            var _s2 = floor(global.time / 1000);
            var _m2 = 0;
            while (_s2 > 59)
            {
                _s2 -= 60;
                _m2 += 1;
            }
            var _str2 = (_s2 < 10) ? ("0" + string(_s2)) : string(_s2);

            draw_text(_sx, _sy, "TIME:  " + string(_m) + ":" + _str + " / " + string(_m2) + ":" + _str2); _sy += _lineH;
            draw_text(_sx, _sy, "SAVES: " + string(global.damsels)); _sy += _lineH;
        }

        draw_set_halign(fa_center);
        draw_set_font(global.myFont);
        draw_text(gw/2, gh/2 - 40, "PAUSED");

        draw_set_font(global.myFontSmall);
        // debug: wording matches vanilla (RETURN/DIE/QUIT, not RESUME/
        // RESTART/QUIT) - still showing the rebindable ACTION name
        // (START/BOMB/ROPE), not a hardcoded key, same convention the rest
        // of this project's control hints already use
        if (global.gamepadOn) draw_text(gw/2, gh/2 + 24, "START-RETURN   BOMB-DIE   ROPE-QUIT");
        else draw_text(gw/2, gh/2 + 24, "ESC-RETURN   BOMB-DIE   ROPE-QUIT");

        // debug: moved to the very bottom of the screen (its own row,
        // separate from the resume/die/quit controls line above) - split
        // into two rows, F1 GAME SETTINGS / F2 MOD SETTINGS, per request
        draw_text(gw/2, gh - _lineH*2, "F1 - GAME SETTINGS");
        draw_text(gw/2, gh - _lineH, "F2 - MOD SETTINGS");

        draw_set_halign(fa_left);
    }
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
