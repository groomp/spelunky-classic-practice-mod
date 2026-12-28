/// @description Draw the HUD

// debug: force a second attempt at SAVE STATE/LOAD STATE's confirmation
// text here too, same reasoning as the oDebugItemMenu force-draw just below -
// oScreen's own Draw GUI dispatch isn't reliable enough on its own (confirmed:
// the message sometimes just didn't appear even though the save/load itself
// worked) - see scrDrawSaveConfirm() for the shared draw/timer logic
scrDrawSaveConfirm();

// debug: oScreen/Draw_64.gml's own black-rectangle cover for
// global.olmecFixHidden has been confirmed (via a user-recorded video,
// frame-matched against TEMPDEBUG4 state logs) to sometimes just not render
// on a death retry (room_goto(rOlmec) called from within rOlmec itself -
// possibly a same-room reload quirk affecting persistent-instance draw
// dispatch) even though the flag itself is correctly true the whole time -
// the HUD/ITEMS/WARP text this same event draws below was clearly visible in
// that leaked frame, proving THIS event's own dispatch is reliable even when
// oScreen's isn't. So this is a second, independent black cover - not
// relying on oScreen at all - using whichever of the two actually fires
if (global.olmecFixHidden)
{
    draw_set_color(c_black);
    draw_rectangle(-10000, -10000, 10000, 10000, false);
    exit;
}

// debug: this event's own dispatch is unreliable after an
// instance_deactivate_all/instance_activate_all cycle (confirmed: it stops
// firing after a pause/resume) - but routing everything through oScreen's
// Draw GUI permanently caused a different problem: oScreen is persistent, so
// it can draw during the first frame(s) of a fresh room before the view/GUI
// size sync has actually settled, cropping everything, which this
// room-placed, freshly-created-per-room event never hit before. So this
// draws normally by default, and oScreen only takes over as a fallback once
// a pause/resume has actually happened in the current room (see
// oScreen.hudFallbackActive) - that's the one point this event is confirmed
// to break, and by then any room-transition timing risk is long past.
if (instance_exists(oScreen) and oScreen.hudFallbackActive) exit;

var _gw = __view_get( e__VW.WView, 0 );
var _gh = __view_get( e__VW.HView, 0 );
if (display_get_gui_width() != _gw or display_get_gui_height() != _gh)
{
    display_set_gui_size(_gw, _gh);
}

// oDebugItemMenu's own Draw GUI event never fires through the engine's normal
// per-frame dispatch for this persistent instance (reason unconfirmed), so it's
// driven manually from here instead, where Draw GUI is known to run every frame.
with (oDebugItemMenu)
{
    event_perform(8, 64);
}

scrDrawHUD()

if (global.messageTimer > 0)
{
    draw_set_font(global.myFontSmall);
    draw_set_color(c_white);
    strLen = string_length(global.message)*8;
    n = 320 - strLen;
    n = ceil(n / 2);
    draw_text(n, 216, string_hash_to_newline(string(global.message)));

    if (not isRoom("rTutorial")) draw_set_color(c_yellow);
    strLen = string_length(global.message2)*8;
    n = 320 - strLen;
    n = ceil(n / 2);
    draw_text(n, 224, string_hash_to_newline(string(global.message2)));

    global.messageTimer -= 1;
}
