scrReadStats();
scrInit();

instance_create(0, 0, oDebugItemMenu);

//instance_create(0,0,oScreenFirst)
//instance_create(0,0,oScreenLast)

py = 0; // player Y coord

// screen base(view_wview and view_hview)
screen_x = 0;
screen_y = 0;
screen_w = 960//browser_height*(960/720) //960//320;
screen_h = 720//browser_height//720//240;
screen_scale = global.screenScale;

enabled = true;

// pause
// debug: this used to read "pSurf = -1 surface_create(screen_w,screen_h);"
// with no operator/semicolon between the two - GML's optional-semicolon
// grammar silently split that into two real statements instead of erroring:
// pSurf got its intended -1 "disabled" sentinel, but the surface_create()
// call right after it still ran as its own statement, orphaning a real
// ~960x720 GPU surface every time (its return value, the new surface's ID,
// was never stored anywhere to free later) - a permanent VRAM leak on
// every oScreen creation. Matches the working pattern right below
// (screen = -1; //surface_create(...)) - disable the sentinel, comment out
// the call instead of letting it run unassigned.
pSurf = -1; //surface_create(screen_w,screen_h);  //    MJD
canPause = true;
paused = false;

// debug: oGame's own Draw GUI event stops firing after a pause/resume cycle
// (instance_deactivate_all/instance_activate_all) - oScreen takes over
// drawing the HUD/menu as a fallback once that's happened, see
// oScreen/Draw_64.gml and oScreen/Step_1.gml
hudFallbackActive = false;

// create a surface for the whole screen to be drawn on
screen = -1; //surface_create(screen_w,screen_h);
darkSurf = surface_create(screen_w,screen_h);

/*
if (screen)
{
    surface_set_target(screen);
    draw_clear(c_black);
}
*/
// set up rooms
var w,h;
w = 320 * screen_scale;
h = 240 * screen_scale;

// debug: WINDOW SIZE should only ever affect windowed mode - if starting in
// fullscreen (off by default, but a saved settings.cfg could still have it
// on), force a clean 320x240 base here instead of letting a scaled w/h
// compound with GameMaker's own native fullscreen auto-scaling, the same
// double-zoom bug fixed for the live FULLSCREEN toggle in
// oDebugItemMenu/Step_0.gml - see its own comment for the full story
if (global.fullscreen)
{
    w = 320;
    h = 240;
}

window_set_size(w, h);

// debug: factored out into scrApplyRoomViews(w,h), callable again later any
// time WINDOW SIZE/FULLSCREEN/BORDERLESS change live - see its own comment
// for why that's necessary (level rooms rebuild their camera from scratch
// from THEIR OWN stored room_set_view config every time they're re-entered,
// discarding any earlier live-only view/port tweak the moment a new level
// loads). Always (320,240), not w,h - every room's port stays native now,
// with GameMaker's own automatic output scaling (not a manually-grown port)
// stretching it to fill whatever size the window actually is. Harmless that
// this gets immediately re-baked again by scrApplyBorderless() below either
// way (which itself calls scrApplyScreenScale() in the non-borderless case)
scrApplyRoomViews();

// debug: scrInit() (called at the very top of this event) already called
// scrApplyBorderless() once to restore a saved BORDERLESS FULLSCREEN state -
// but that ran before window_set_size(w,h) and the room_set_view calls
// above, which unconditionally re-set the window to the small windowed
// size regardless, silently undoing it (confirmed - a saved borderless=1
// loaded fine, border stayed hidden, but the window itself stayed small
// since this is what overwrote it moments later). Re-running it here last
// re-applies the correct fullscreen/borderless window+view/port state for
// whichever is actually active, instead of duplicating that branching logic
// a third time - a no-op for the common plain-windowed case.
scrApplyBorderless();

// this will destroy the screen object if surfaces are not supported on the graphics card, reverting to the viewport method
/*if (screen == -1) game_end2();
else*/
 room_goto_next();

/* */
/*  */
