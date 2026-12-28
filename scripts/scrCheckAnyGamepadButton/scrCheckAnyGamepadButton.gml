function scrCheckAnyGamepadButton() {
	//
	// scrCheckAnyGamepadButton()
	//
	// Returns the first gp_* button constant that was just pressed on the
	// real connected gamepad slot (__joystick_2_gamepad(0), same lookup
	// oGamepad/Step_0.gml uses), or -1 if none/no gamepad. Used by the
	// SETTINGS panel's gamepad rebind rows, the same way the KeyPress_1
	// (Any Key) event is used for keyboard rebinding - there's no "any
	// gamepad button" event, so this just scans the buttons that matter
	// for this game (face buttons, bumpers, triggers, select/start, sticks).
	//

	var _gp = __joystick_2_gamepad(0);
	if (not gamepad_is_connected(_gp)) return -1;

	var _candidates = [
	    gp_face1, gp_face2, gp_face3, gp_face4,
	    gp_shoulderl, gp_shoulderr, gp_shoulderlb, gp_shoulderrb,
	    gp_select, gp_start, gp_stickl, gp_stickr,
	];

	for (var i = 0; i < array_length(_candidates); i += 1)
	{
	    if (gamepad_button_check_pressed(_gp, _candidates[i])) return _candidates[i];
	}

	return -1;
}
