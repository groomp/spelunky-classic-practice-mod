function scrApplyBorderless() {
	//
	// scrApplyBorderless()
	//
	// BORDERLESS didn't actually do anything visible before - it only called
	// window_set_showborder(false) on a window still sized to the normal
	// small screenScale*320x240 box, so hiding the border barely looked
	// different. This makes it its own real "fullscreen windowed" mode: hide
	// the border AND stretch the window to cover the whole display. Mutually
	// exclusive with exclusive FULLSCREEN (oDebugItemMenu/Step_0.gml turns
	// the other one off whenever either toggle is switched on) since both
	// modes cover the whole screen, just through different APIs.
	//
	// debug: never do anything while global.fullscreen is true - real
	// exclusive fullscreen (window_set_fullscreen) handles its own sizing/
	// scaling natively, and manually resizing/repositioning a window
	// GameMaker just put into fullscreen stacks a stray extra zoom on top of
	// that (confirmed - this is what made FULLSCREEN itself look "zoomed in
	// too much" when something upstream called this while fullscreen was on)
	if (global.fullscreen) exit;

	if (global.borderless)
	{
		var _dw = display_get_width();
		var _dh = display_get_height();

		// debug: resize/reposition BEFORE hiding the border, not after -
		// doing it in the opposite order (hide border, then resize in the
		// same instant) left the window at its old small size instead of
		// growing to fill the display, as if the resize call raced against
		// Windows still finishing the border-style change (confirmed - the
		// window stayed small and pinned at (0,0) with the border gone)
		window_set_position(0, 0);
		window_set_size(_dw, _dh);
		window_set_showborder(false);

		// debug: manually computing a scale/pillarbox for the view/port (and
		// separately for GUI size) kept looking either distorted, blown-up/
		// blocky, or mismatched between a crisp GUI and a magnified world -
		// several attempts, never right. Real exclusive FULLSCREEN looks
		// correct at the exact same effective zoom (same 320x240 source,
		// same real monitor) by doing none of that manual math at all - it
		// just resets view/port to a clean native 320x240 (see the matching
		// FULLSCREEN toggle block above) and leaves GameMaker's own native
		// scaling to stretch the whole finished frame - world and GUI
		// together - to fill the window. Doing the literal same thing here
		// (just with a borderless window instead of real exclusive
		// fullscreen) should look identical, instead of trying to reinvent
		// what that scaling already does correctly.
		// debug: keeps every OTHER room's own stored camera config in sync
		// too, same reasoning as scrApplyScreenScale() - otherwise this only
		// affected the CURRENTLY active room and got silently discarded the
		// next time a level was (re)generated
		scrApplyRoomViews();

		if (view_enabled)
		{
			__view_set(e__VW.WView, 0, 320);
			__view_set(e__VW.HView, 0, 240);
			view_set_xport(0, 0);
			view_set_yport(0, 0);
			view_set_wport(0, 320);
			view_set_hport(0, 240);

			// debug: re-center on the player right after resizing the view -
			// see scrApplyScreenScale's matching comment for why this can't
			// be left to the object-follow deadzone to fix on its own.
			// Deliberately NOT clamped to room_width/room_height - that's
			// just the declared room canvas size, not the actual generated
			// level's extent, so clamping to it pins the camera to a small
			// corner far from the player instead of following them
			if (instance_exists(oPlayer1))
			{
				__view_set(e__VW.XView, 0, oPlayer1.x - 160);
				__view_set(e__VW.YView, 0, oPlayer1.y - 120);
			}
		}
	}
	else
	{
		// debug: same reordering as above, mirrored - restore the normal
		// windowed size first, then bring the border back last
		scrApplyScreenScale();

		// debug: derive GUI size from the view scrApplyScreenScale() just
		// set, not a hardcoded scale*320x240 - every OTHER place that sets
		// GUI size in this project (oGame/Draw_64.gml, oScreen/Draw_64.gml,
		// scrDrawGameOverlay) does it this way, since non-level rooms keep
		// the view at native 320x240 (letterboxed) regardless of
		// screenScale. Hardcoding scale*320x240 here mismatched that for
		// non-level rooms (confirmed - GUI reported 960x720 at 3X while the
		// view/port stayed a native 320x240, so anything positioned with
		// GUI-based math rendered squeezed into that small native area
		// instead of the full window)
		if (view_enabled)
		{
			display_set_gui_size(__view_get(e__VW.WView, 0), __view_get(e__VW.HView, 0));
		}

		// debug: re-center - borderless pinned the window to (0,0) for the
		// display-filling stretch above, so coming back from it needs to
		// move the now-small window back to the middle of the screen
		// instead of leaving it stuck in the top-left corner
		var _w = 320 * global.screenScale;
		var _h = 240 * global.screenScale;
		window_set_position(floor((display_get_width() - _w) / 2), floor((display_get_height() - _h) / 2));

		window_set_showborder(true);
	}
}
