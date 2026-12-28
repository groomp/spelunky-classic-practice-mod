function scrDrawSaveConfirm() {
	// SAVE STATE/LOAD STATE's on-screen confirmation text. Called from BOTH
	// oScreen/Draw_64.gml and oGame/Draw_64.gml (see oGame's own comment on
	// oDebugItemMenu's Draw GUI "never firing through the engine's normal
	// per-frame dispatch for this persistent instance, reason unconfirmed" -
	// the same unreliable-dispatch affliction can hit oScreen's own Draw GUI
	// event too, which is why the message sometimes silently didn't appear
	// even though the save/load itself worked fine). Harmless if both fire
	// in the same frame - same text drawn twice in the same spot, timer just
	// ticks down a little faster that one frame
	if (global.ssConfirmTimer > 0)
	{
	    var _gw = display_get_gui_width();
	    var _gh = display_get_gui_height();
	    draw_set_font(global.myFontSmall);
	    draw_set_color(global.ssConfirmColor);
	    draw_set_halign(fa_center);
	    draw_set_valign(fa_top);
	    draw_text(_gw / 2, _gh - 24, global.ssConfirmText);
	    draw_set_halign(fa_left);
	    draw_set_valign(fa_top);
	    global.ssConfirmTimer -= 1;
	}
}
