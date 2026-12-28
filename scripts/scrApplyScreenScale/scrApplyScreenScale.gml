function scrApplyScreenScale() {
	//
	// scrApplyScreenScale()
	//
	// Apply global.screenScale (1-4) to the actual window + current room's
	// view. oScreen/Create_0.gml sets every room's view from this same value
	// at game start (screen_scale = global.screenScale) - this is just the
	// live-update path for changing it mid-session from the SETTINGS panel,
	// same idea as scrSaveSettingsCfg() persisting it.
	//
	// debug: this used to manually GROW THE PORT to w,h to blow up the
	// native 320x240 view - a totally different, bespoke scaling mechanism
	// from FULLSCREEN/BORDERLESS, which instead keep the port at native
	// 320x240 everywhere and just resize the WINDOW, letting GameMaker's
	// own automatic whole-output scaling (project's Windows options ->
	// Scaling) stretch that fixed canvas up to fill it. The manual
	// port-growing version is what caused every camera/positioning bug in
	// WINDOW SIZE specifically (stuck camera, void past the room edge,
	// wrong recenter math) - BORDERLESS/FULLSCREEN never had any of those
	// problems because they never touch the port at all. This now does the
	// literal same thing BORDERLESS does (see scrApplyBorderless), just
	// resizing the window to w,h instead of the full display
	//
	// debug: does nothing while global.fullscreen is true - real exclusive
	// fullscreen (window_set_fullscreen) handles its own sizing/scaling
	// natively, and window_set_size()/view_set_wport() here would conflict
	// with that and stack a stray extra zoom on top (confirmed - this is
	// what made WINDOW SIZE changes look "zoomed in too much" while in
	// fullscreen, despite this function's own now-wrong old comment
	// claiming it was harmless to call then). global.screenScale/
	// global.fullscreen themselves are still updated by the caller either
	// way, so this just takes effect next time fullscreen is turned off.
	if (global.fullscreen) exit;

	// debug: same deal for BORDERLESS FULLSCREEN - it always fills the whole
	// display regardless of global.screenScale, so WINDOW SIZE (a purely
	// windowed-mode setting) must not touch the window/view while it's
	// active either, or it shrinks the window right out of that
	// display-filling state (confirmed - that's what "window size is
	// affecting borderless" was). Takes effect next time BORDERLESS turns
	// off, same as the fullscreen case above.
	if (global.borderless) exit;

	var w = 320 * global.screenScale;
	var h = 240 * global.screenScale;

	window_set_size(w, h);

	// debug: keeps every OTHER room's own stored camera config (used fresh
	// each time that room is re-entered, e.g. every level attempt) in sync
	// too - without this, the live view_set_* calls below only affected the
	// CURRENTLY active room, and the change got silently discarded the next
	// time a level was (re)generated (confirmed - see scrApplyRoomViews's
	// own comment for the full story). Always (320,240) now, never w,h -
	// see this function's own top comment for why
	scrApplyRoomViews();

	if (view_enabled)
	{
	    __view_set(e__VW.WView, 0, 320);
	    __view_set(e__VW.HView, 0, 240);
	    view_set_xport(0, 0);
	    view_set_yport(0, 0);
	    view_set_wport(0, 320);
	    view_set_hport(0, 240);

	    // debug: re-center the camera on the player immediately after -
	    // oPlayer1's own object-follow deadzone (hborder/vborder, see
	    // room_set_view) only recenters once the player EXITS it, which
	    // doesn't happen on its own just from a resize, so this can't rely
	    // on that to self-correct. NOT clamped to room_width/room_height -
	    // that's just the declared room canvas size, not the actual
	    // generated level's extent (these levels scroll well past it), so
	    // clamping to it pinned the camera to a small corner far from the
	    // player instead. Matches scrApplyBorderless's own unclamped version
	    if (isLevel() and not isRoom("rOlmec") and instance_exists(oPlayer1))
	    {
	        __view_set(e__VW.XView, 0, oPlayer1.x - 160);
	        __view_set(e__VW.YView, 0, oPlayer1.y - 120);
	    }
	}
}
