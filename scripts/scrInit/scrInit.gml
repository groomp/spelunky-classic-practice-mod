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
	global.screenScale = 3; // debug: default WINDOW SIZE for a fresh install (no settings.cfg yet)
	global.musicVol = 15;
	global.soundVol = 15;

	// debug: SAVE STATE/LOAD STATE music restore - which track is actually
	// playing right now and its own audio_play_sound instance id, kept up
	// to date by playMusic.gml every time it actually starts a new track
	// (not just a no-op re-call on an already-playing one). scrSaveState()
	// reads these to capture the track + its current position;
	// scrLoadState() reads global.ssMusicAsset/ssMusicPosition (captured
	// FROM these at save time) to restore it. -1 means "nothing playing yet"
	global.currentMusicAsset = -1;
	global.currentMusicInstance = -1;
	global.borderless = false;
	global.infiniteMattock = false;
	global.godMode = false;
	global.allowDownTeleport = false;
	global.gameSpeedMult = 1;
	global.hardMode = false;
	global.olmecNoSpawn = false;
	global.showGameOver = true;
	global.infiniteSupplies = false;
	global.hideUI = false;
	// debug: RANDOMIZER mod (oDebugItemMenu's modRowRandomizer) - single
	// switch for cosmetic tile reskin, enemy-type swap, equal-odds crates,
	// and random shop pools (see each one's own comment at its actual
	// hook: wall objects' own Create events, oEnemy/Step_0.gml,
	// scrGenerateItem.gml, scrShopItemsGen.gml). Session-only, same as
	// every other mod toggle above - not written in scrSaveSettingsCfg.gml
	global.modRandomizer = false;

	// debug: HARD MODE's 3-Olmec fight (oOlmec/Create_0.gml) - re-entrancy
	// guard so the 2 cloned Olmecs don't each try to spawn 2 more of their
	// own when their own Create event runs
	global.spawningOlmecClones = false;

	// debug: HARD MODE's yellow-ball boss-spawn pool (oYellowBall/Step_0.gml)
	// can create a full oOlmec as a minion - Create_0.gml can't otherwise
	// tell that apart from the room's own original boss placement, so it was
	// running the full camera-lock/pre-awake-intro sequence AND cascading
	// into spawning 2 MORE clones of itself for every single one. Same guard
	// pattern as global.spawningOlmecClones above
	global.spawningMinionOlmec = false;

	// debug: HARD MODE's 3-Olmec fight - the one true (non-clone, non-
	// Randomizer, non-minion) Olmec sets this to its own id, in its own
	// Create_0.gml, so CLONEWAIT clones know when the real intro is done,
	// and oOlmec/Step_0.gml's skip-flag bookkeeping knows which single
	// instance should drive it. Was never declared here at all - fine as
	// long as SOME Olmec takes that branch before any Olmec's Step reads
	// it, but a Randomizer-mode Olmec (which always skips that branch -
	// see Create_0.gml's modRandomizer check, which runs first) reading it
	// as the very first Olmec created all session crashed with "not set
	// before reading it". noone is a safe default: "id == noone" is simply
	// never true for a real instance, so Step_0's gating block just never
	// runs for a Randomizer-only Olmec, which is correct - it never needed
	// that bookkeeping anyway
	global.olmecMainOlmec = noone;

	// debug: RANDOMIZER - per request, Olmec can't turn up via the general
	// enemy-swap sweep's boss-slot branch (scrInitLevel.gml - a Yeti King/
	// Alien Boss/Tomb Lord spot can become him, since those are the only
	// non-his-own-level spots roomy enough) until the first 20 such random
	// spawns have already happened this session. Counts every instance
	// that sweep considers, not just ones that land on Olmec - explicitly
	// NOT tied to the yellow-ball boss pool (a separate ask) or to the 20
	// enemies scrInitLevel.gml adds to Olmec's own level (those never pick
	// Olmec regardless)
	global.randomizerSpawnCount = 0;

	// debug: RANDOMIZER - per request, the 20 enemies scrInitLevel.gml adds
	// to Olmec's level get deactivated (instance_deactivate_object) right
	// at spawn so they can't act (including ranged attacks) while the
	// player is helpless through the real intro/wake-up sequence - every
	// id pushed here gets reactivated (instance_activate_object) by
	// oOlmec/Step_0.gml the moment that instance's status actually reaches
	// IDLE, then the array's cleared
	global.randomizerFrozenEnemies = [];

	// debug: SAVE STATE/LOAD STATE (oDebugItemMenu's Mod Settings) - session
	// only, never written to settings.cfg. A position/stats practice
	// checkpoint, not a true engine savestate (see modRowSaveState's own
	// comment in oDebugItemMenu/Step_0.gml for why) - ssValid starts false
	// so LOAD STATE is inert until something's actually been saved this session
	global.ssValid = false;
	global.ssLevelId = noone;
	global.ssCurrLevel = noone;
	global.ssSeed = 0;
	global.ssRoom = noone;
	global.ssLevelEffectiveSeed = 0;
	global.ssGlobals = {};
	// debug: fingerprints a specific level GENERATION, not just a level
	// NUMBER - scrInitLevel() increments this every time it runs (see its
	// own comment). oLevel.id alone isn't reliable for this: re-warping
	// into the same level number destroys the old oLevel and creates a
	// fresh one, and GameMaker reuses freed instance ids, so in a short
	// save/warp/load sequence the new oLevel can easily get the exact same
	// id number as the old one - this counter can't collide like that
	global.ssGenerationId = 0;
	global.ssSavedGenerationId = noone;
	// debug: LOAD STATE's cross-level warp (scrLoadStateCrossLevel()) -
	// checked every single level load in oGame/Create_0.gml, so this needs
	// a real default from boot, not just whenever a save/load first happens
	global.ssPendingCrossLevelLoad = false;

	// debug: tracks solid terrain (walls/blocks/ice, anything oSolid-based)
	// destroyed by a bomb or mattock SINCE the last SAVE STATE, so LOAD STATE
	// can recreate it - see scrTrackDestroyedTerrain() (where this gets
	// appended to) and scrLoadState's own comment for why
	global.ssDestroyedTerrain = [];

	// debug: every enemy/item/treasure/pushable block snapshotted by the
	// last SAVE STATE (scrSaveStateCaptureInstance()) - LOAD STATE destroys
	// whatever's currently there and recreates exactly this, which is what
	// makes it an actual rewind instead of just a position reset
	global.ssInstances = [];
	// debug: Olmec's own snapshot - restored in place, not destroyed and
	// recreated, see scrSaveState's own comment for why
	global.ssOlmec = [];

	// debug: SAVE STATE's on-screen confirmation uses its own dedicated
	// timer/text, not the shared global.message/messageTimer system every
	// other in-game message uses - that system only counts down in some
	// contexts (oLevel/Draw_0.gml gates its own countdown behind
	// "not global.darkLevel", and oGame's own Draw GUI dispatch has its own
	// confirmed reliability issues after a pause/resume cycle - see
	// oGame/Draw_64.gml's comment), which is exactly why "STATE SAVED" could
	// get stuck on screen. Drawn/decremented unconditionally from oScreen's
	// own Draw GUI event instead (oScreen/Draw_64.gml) - that instance always
	// stays active, pause or not, so this always counts down reliably
	global.ssConfirmText = "";
	global.ssConfirmColor = c_yellow;
	global.ssConfirmTimer = 0;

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
	global.keySaveStateVal = vk_f8;
	global.keyLoadStateVal = vk_f9;
	global.keyHideUIVal = vk_f3;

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
	        file_text_readln(file);

	        // debug: infiniteMattock/godMode/allowDownTeleport/gameSpeedMult/
	        // hardMode used to be read back here. They're intentionally no
	        // longer persisted - these are per-run cheat/practice toggles
	        // that should always come back OFF (scrInit()'s own defaults
	        // above) the next time the game is launched, not whatever they
	        // were left at last session. keySaveStateVal/keyLoadStateVal are
	        // a real key-binding preference though, so those still persist
	        // same as before - an old file missing them just leaves
	        // scrInit()'s own F8/F9 defaults in place
	        if (not file_text_eof(file))
	        {
	            global.keySaveStateVal = real(file_text_read_string(file));
	            file_text_readln(file);

	            if (not file_text_eof(file))
	            {
	                global.keyLoadStateVal = real(file_text_read_string(file));
	                file_text_readln(file);

	                if (not file_text_eof(file))
	                {
	                    global.keyHideUIVal = real(file_text_read_string(file));
	                }
	            }
	        }
	    }
	    file_text_close(file);
	}

	if (global.screenScale > 4) global.screenScale = 4;
	if (global.screenScale < 1) global.screenScale = 1;

	if (global.musicVol > 17) global.musicVol = 17;
	if (global.musicVol < 0) global.musicVol = 0;
	if (global.soundVol > 17) global.soundVol = 17;
	if (global.soundVol < 0) global.soundVol = 0;

	global.gameSpeedMult = clamp(global.gameSpeedMult, 0.1, 5);
	scrApplyGameSpeed();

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
