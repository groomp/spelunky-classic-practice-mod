function scrDrawGameOverlay() {
	// debug: temporary proof this is actually getting called, once per room
	// (not just once ever) - remove once the "mod menu disappeared" report is
	// diagnosed
	if (not variable_global_exists("debugOverlayLastRoom")) global.debugOverlayLastRoom = -1;
	if (global.debugOverlayLastRoom != room)
	{
	    global.debugOverlayLastRoom = room;
	    var _menuInfo = "n/a";
	    if (instance_exists(oDebugItemMenu))
	    {
	        with (oDebugItemMenu)
	        {
	            _menuInfo = "menuX=" + string(menuX) + " menuY=" + string(menuY) + " open=" + string(open);
	        }
	    }
	    show_debug_message("OVERLAY: scrDrawGameOverlay call, room=" + room_get_name(room) + " oDebugItemMenuExists=" + string(instance_exists(oDebugItemMenu)) + " " + _menuInfo);
	}

	// debug: this is oGame's original Draw GUI event content, moved into a
	// script so it can be driven manually (from oScreen's own Draw GUI event,
	// which never misses a frame) instead of relying on oGame's own Draw GUI
	// event to auto-dispatch - that stopped firing reliably after an
	// instance_deactivate_all/instance_activate_all pause cycle, taking the
	// HUD (and oDebugItemMenu's own Draw GUI, which this also drives) down
	// with it. Call this with (oGame) { scrDrawGameOverlay(); } for instance context.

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
}
