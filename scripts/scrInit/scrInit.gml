function scrInit() {
	//
	// scrInit()
	//
	// Initialize the game (mostly controls and audio).
	//

	/**********************************************************************************
	    Copyright (c) 2008, 2009 Derek Yu and Mossmouth, LLC
    
	    This file is part of Spelunky.

	    You can redistribute and/or modify Spelunky, including its source code, under
	    the terms of the Spelunky User License.

	    Spelunky is distributed in the hope that it will be entertaining and useful,
	    but WITHOUT WARRANTY.  Please see the Spelunky User License for more details.

	    The Spelunky User License should be available in "Game Information", which
	    can be found in the Resource Explorer, or as an external file called COPYING.
	    If not, please obtain a new copy of Spelunky from <http://spelunkyworld.com/>
    
	***********************************************************************************/

	initMusic()

	startGame = false;
	window_set_cursor(cr_none);

	global.myFont = font_add_sprite(sFont, ord(" "), false, 0);
	global.myFontSmall = font_add_sprite(sFontSmall, ord(" "), false, 0);
	global.fullscreen = false;
	global.graphicsHigh = true;
	global.downToRun = true;
	global.gamepadOn = false;
	global.screenScale = 1;
	global.musicVol = 15;
	global.soundVol = 15;
	global.borderless = false;

	global.keyUpVal = vk_up;
	global.keyDownVal = vk_down;
	global.keyLeftVal = vk_left;
	global.keyRightVal = vk_right;
	global.keyJumpVal = ord("Z");
	global.keyAttackVal = ord("X");
	global.keyItemVal = ord("C");
	global.keyRunVal = vk_shift;
	global.keyBombVal = ord("A");
	global.keyRopeVal = ord("S");
	global.keyFlareVal = ord("F");
	global.keyPayVal = ord("P");

	// debug: these used to be legacy joystick_check_button() button indices
	// (1-20) read against joyid, which oGamepad/Step_0.gml had hardcoded to
	// slot 0 for run/bomb/rope/flare/pay - often a phantom device on
	// Windows, so those five silently never worked on a real controller.
	// Switched to gp_* button constants so everything goes through the
	// modern gamepad_button_check() API against the real detected slot.
	global.joyJumpVal = gp_face1;       // A / Cross
	global.joyAttackVal = gp_face3;     // X / Square
	global.joyItemVal = gp_shoulderl;   // LB
	global.joyRunVal = gp_shoulderrb;   // RT
	global.joyBombVal = gp_face2;       // B / Circle
	global.joyRopeVal = gp_face4;       // Y / Triangle
	global.joyFlareVal = gp_shoulderlb; // LT - flares aren't used any more, kept only so gamepad.cfg's format stays fixed-width
	global.joyPayVal = gp_select;       // Back/Select
	global.joyStartVal = gp_start;

	file = file_text_open_read("settings.cfg");
	if (file)
	{
	    str = file_text_read_string(file);
	    if (str == "0") global.fullscreen = false;
	    file_text_readln(file);
	    str = file_text_read_string(file);
	    if (str == "0") global.graphicsHigh = false;
	    file_text_readln(file);
	    str = file_text_read_string(file);
	    if (str == "0") global.downToRun = false;
	    file_text_readln(file);
	    str = file_text_read_string(file);
	    if (str == "0") global.gamepadOn = false;
	    else global.gamepadOn = true;
	    file_text_readln(file);
	    // debug: this used to immediately overwrite itself back to 1 right
	    // after reading - the saved value from settings.cfg was discarded
	    // every launch, which is also why oScreen/Create_0.gml's own
	    // screen_scale had been hardcoded to 1 instead of this var
	    global.screenScale = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.musicVol = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.soundVol = real(file_text_read_string(file));
	    file_text_readln(file);
	    // debug: borderless was added after settings.cfg already existed for
	    // some players - an old file just won't have this line, so check eof
	    // instead of assuming it's there and leave global.borderless at its
	    // scrInit() default (false) when it isn't
	    if (not file_text_eof(file))
	    {
	        str = file_text_read_string(file);
	        global.borderless = (str == "1");
	    }
	    file_text_close(file);
	}

	if (global.screenScale > 4) global.screenScale = 4;
	if (global.screenScale < 1) global.screenScale = 1;

	if (global.musicVol > 17) global.musicVol = 17;
	if (global.musicVol < 0) global.musicVol = 0;
	if (global.soundVol > 17) global.soundVol = 17;
	if (global.soundVol < 0) global.soundVol = 0;

	// debug: global.fullscreen was only ever read/written as a checkbox flag
	// (oCheckBox) - nothing ever actually called window_set_fullscreen with
	// it, so a saved "unchecked" preference silently did nothing. Defaults
	// to false now (requested - don't force fullscreen on first launch);
	// option_windows_start_fullscreen is also off so the window doesn't
	// flash fullscreen->windowed on startup before this line even runs.
	window_set_fullscreen(global.fullscreen);
	scrApplyBorderless();

	file = file_text_open_read("keys.cfg");
	if (file)
	{
	    global.keyUpVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyDownVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyLeftVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyRightVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyJumpVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyAttackVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyItemVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyRunVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyBombVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyRopeVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyFlareVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.keyPayVal = real(file_text_read_string(file));
	    file_text_close(file);
	}

	file = file_text_open_read("gamepad.cfg");
	if (file)
	{
	    global.joyJumpVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyAttackVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyItemVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyRunVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyBombVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyRopeVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyFlareVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyPayVal = real(file_text_read_string(file));
	    file_text_readln(file);
	    global.joyStartVal = real(file_text_read_string(file));
	    file_text_close(file);
	}

	// debug: factored out to scrApplySoundVolumes() so the SETTINGS panel's
	// MUSIC VOL/SOUND VOL rows (oDebugItemMenu/Step_0.gml) can re-run this
	// live too, instead of only ever applying once here at startup - without
	// that, changing those in-game updated the saved globals but never
	// re-applied them to an already-loaded sound, so the sliders looked like
	// they barely did anything until the next launch
	scrApplySoundVolumes();

	if (not joystick_exists(1) and not joystick_exists(2)) global.gamepadOn = false;

	globalvar gamepad;
	gamepad = instance_create(0, 0, oGamepad);

	// if (not joystick_exists(1) and not joystick_exists(2)) global.gamepadOn = false;


}
