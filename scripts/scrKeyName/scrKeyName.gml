function scrKeyName(code) {
	//
	// scrKeyName(code)
	//
	// Display name for a vk_* keycode, for the in-menu key rebind rows.
	// Same mapping oKeyConfig/Draw_0.gml already used for the (orphaned)
	// vanilla rebind screen, just returned as a string instead of drawn.
	//

	switch (code)
	{
	    case vk_up: return "UP ARR";
	    case vk_down: return "DOWN ARR";
	    case vk_left: return "LEFT ARR";
	    case vk_right: return "RIGHT ARR";
	    case vk_shift: return "SHIFT";
	    case vk_control: return "CTRL";
	    case vk_alt: return "ALT";
	    case vk_space: return "SPACE";
	    case vk_enter: return "ENTER";
	    case vk_tab: return "TAB";
	    case vk_backspace: return "BACKSPACE";
	}

	if (code >= ord("A") and code <= ord("Z")) return chr(code);

	return "KEY " + string(code);
}
