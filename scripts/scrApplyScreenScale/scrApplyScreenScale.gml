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
	// debug: only grows wview/hview (how much room-space the camera
	// captures) in the 5 freely-scrolling procedural levels - everywhere
	// else (menus/cutscenes/rOlmec's contained, scripted boss arena) keeps
	// the view at native 320x240 and centers it in the bigger window
	// (letterboxed) instead of stretching it to fill, same as
	// oScreen/Create_0.gml's initial setup - stretching a fixed-composition
	// room either looked blurry/blocky or risked revealing both halves of a
	// scripted scene at once if the view grew instead. See the matching
	// comment in oScreen/Create_0.gml for the full reasoning.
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
	// own comment for the full story)
	scrApplyRoomViews(w, h);

	if (view_enabled)
	{
	    if (isLevel() and not isRoom("rOlmec"))
	    {
	        // debug: view size is a camera property here, set through
	        // __view_set (camera_set_view_size underneath) - view_set_wview/
	        // hview aren't real functions in this project's GameMaker version
	        __view_set(e__VW.WView, 0, w);
	        __view_set(e__VW.HView, 0, h);
	        view_set_xport(0, 0);
	        view_set_yport(0, 0);
	        view_set_wport(0, w);
	        view_set_hport(0, h);
	    }
	    else
	    {
	        // debug: letterbox - center the native 320x240 view/port instead
	        // of stretching it to fill the bigger window
	        view_set_xport(0, floor((w - 320) / 2));
	        view_set_yport(0, floor((h - 240) / 2));
	        view_set_wport(0, 320);
	        view_set_hport(0, 240);
	    }
	}
}
