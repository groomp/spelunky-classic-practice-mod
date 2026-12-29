function scrToggleFullscreen() {
	//
	// scrToggleFullscreen()
	//
	// Factored out of oDebugItemMenu/Step_0.gml's FULLSCREEN menu-row click
	// handler so ALT+ENTER (oScreen/Step_1.gml) can trigger the exact same
	// toggle instead of GameMaker's own built-in ALT+ENTER handling
	// (option_windows_allow_fullscreen_switching, now turned off in the
	// Windows build options) - that silently called window_set_fullscreen()
	// directly, with no way for the game to find out it happened, leaving
	// global.fullscreen/global.borderless out of sync with the real window
	// state (confirmed: BORDERLESS afterward got applied on top of an
	// already-real-fullscreen window and came out glitchy). Routing ALT+
	// ENTER through this same function keeps everything in sync instead.
	//
	// FULLSCREEN toggle - mutually exclusive with BORDERLESS (both cover
	// the whole screen, just through different APIs; see
	// scrApplyBorderless's own comment). Only re-run scrApplyBorderless()
	// when turning fullscreen OFF, to restore the normal windowed size -
	// calling it while turning fullscreen ON manually resized/
	// repositioned a window GameMaker had just put into real exclusive
	// fullscreen, stacking a stray extra zoom on top of its own native
	// fullscreen scaling.
	global.fullscreen = not global.fullscreen;
	if (global.fullscreen) global.borderless = false;
	window_set_fullscreen(global.fullscreen);
	if (global.fullscreen)
	{
		// debug: don't just trust window_set_fullscreen(true) to update the
		// window's own reported size/position on its own - BORDERLESS's
		// proven-working "fill the display" trick explicitly calls
		// window_set_position(0,0) + window_set_size(_dw,_dh) itself rather
		// than relying on any automatic resize, and GameMaker's own output
		// auto-scaling (option_windows_scale) stretches the rendered port
		// to whatever the window LAST reported as its size - if real
		// exclusive fullscreen leaves that stale at the old windowed
		// dimensions instead of updating it to the full display, the
		// rendered content gets stuck rendering at that old small size,
		// anchored in a corner, with the rest of the now-fullscreen window
		// left black (confirmed: this is exactly the "messed up" pattern
		// reported - game content small and offset, black filling the rest)
		window_set_position(0, 0);
		window_set_size(display_get_width(), display_get_height());

		// debug: WINDOW SIZE should only ever affect windowed mode, not
		// fullscreen - but scrApplyScreenScale() leaves whatever it last
		// set (e.g. 640x480 at 2X) sitting on the view/port, and
		// entering fullscreen doesn't clear that on its own. GameMaker's
		// native fullscreen scaling then stretches THAT leftover size to
		// fill the display instead of a clean 320x240, compounding into
		// a double zoom - confirmed: WINDOW SIZE 1X->FULLSCREEN looked
		// right, 2X->FULLSCREEN looked doubly zoomed, for exactly this
		// reason. Resetting to a clean 320x240 base here first means
		// fullscreen always looks the same regardless of whatever
		// WINDOW SIZE was set to beforehand.
		//
		// debug: ALSO keeps every OTHER room's own stored camera config
		// in sync, not just the currently active one - level rooms
		// rebuild their camera from scratch from their OWN stored
		// room_set_view config every time they're re-entered (every
		// level attempt), discarding a live-only view/port change the
		// moment a new level loads (confirmed - see
		// scrApplyRoomViews's own comment for the full story)
		scrApplyRoomViews();

		if (view_enabled)
		{
			// debug: view_set_wview()/view_set_hview() aren't real
			// functions in this project's GameMaker version - view size
			// is a camera property here, set through __view_set (see
			// __view_set_internal.gml), not a direct view_set_* call
			// like wport/hport are
			__view_set(e__VW.WView, 0, 320);
			__view_set(e__VW.HView, 0, 240);
			// debug: this was the actual bug - WINDOWED/BORDERLESS both
			// explicitly zero the port's position too, this branch never
			// did. A leftover non-zero xport/yport from whichever mode was
			// active before left the rendered content shifted away from the
			// corner instead of filling the window, with black everywhere
			// else (confirmed: matches the "messed up"/shifted screenshot)
			view_set_xport(0, 0);
			view_set_yport(0, 0);
			view_set_wport(0, 320);
			view_set_hport(0, 240);

			// debug: set this HERE instead of relying on the per-frame sync
			// in oGame/Draw_64.gml or oScreen's HUD fallback - both only run
			// inside a real level, so toggling FULLSCREEN from the title/hub
			// screen (rTitle, no oGame instance, no pause/hudFallback cycle
			// to trigger the sync) left the GUI coordinate space stale at
			// whatever size it was before - confirmed: this is what sent
			// device_mouse_x_to_gui()'s custom cursor crosshair miles away
			// from the real cursor position after ALT+ENTER into fullscreen
			// while on the title screen
			display_set_gui_size(320, 240);

			// debug: re-center on the player right after resizing the
			// view - see scrApplyScreenScale's matching comment for why
			// this can't be left to the object-follow deadzone to fix
			// on its own
			if (instance_exists(oPlayer1))
			{
				__view_set(e__VW.XView, 0, oPlayer1.x - 160);
				__view_set(e__VW.YView, 0, oPlayer1.y - 120);
			}
		}
	}
	else
	{
		scrApplyBorderless();
	}
	scrSaveSettingsCfg();
}
