function __init_joystick() {
	gml_pragma( "global", "__init_joystick();");
	//#macro __JOYSTICK_2_GAMEPAD	(argument0 == 2) ? global.__jstick_pad2 : global.__jstick_pad1
	// debug: used to be hardcoded to slots 4/5, which only happened to match
	// this one machine's driver setup - find whichever slot(s) are actually
	// connected instead, so it works across different controllers/PCs
	global.__jstick_pad1 = scrFindConnectedGamepadSlot();
	if (global.__jstick_pad1 < 0) global.__jstick_pad1 = 0;
	global.__jstick_pad2 = -1;
	for (var _i = 0; _i < 12; _i += 1)
	{
	    if (_i != global.__jstick_pad1 and gamepad_is_connected(_i))
	    {
	        global.__jstick_pad2 = _i;
	        break;
	    }
	}
	if (global.__jstick_pad2 < 0) global.__jstick_pad2 = 1;
	global.__jstick_povangle = [
									-1,		// 0 - centered
									0,		// 1 - up
									90,		// 2 - right
									45,		// 3 - up and right
									180,	// 4 - down
									-1,		// 5 - down and up (invalid)
									135,	// 6 - down and right
									-1,		// 7 - down, up and right (invalid)
									270,	// 8 - left
									315,	// 9 - left and up
									-1,		// 10 - left and right (invalid)
									-1,		// 11 - left, up and right (invalid)
									225,	// 12 - left and down
									-1,		// 13 - left, down and up (invalid)
									-1,		// 14 - left, down and right (invalid)
									-1,		// 16 - left, right, up and down (invalid)
								];


	// reference the function to ensure that it is brought in
	joystick_process_events(true);


}
