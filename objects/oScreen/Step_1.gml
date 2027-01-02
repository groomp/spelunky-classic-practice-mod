/// @description pause toggle

// debug: ALT+ENTER - GameMaker's own built-in handling
// (option_windows_allow_fullscreen_switching) already does the actual
// window_set_fullscreen() switch natively and correctly (confirmed working
// perfectly before any of this - reimplementing it manually in GML, with
// our own window_set_size/position/view/port calls on top, only broke it).
// This does NOT touch the window at all - just mirrors the resulting state
// into global.fullscreen/global.borderless so the Mod Settings FULLSCREEN
// checkbox reflects reality afterward, since the engine's own toggle has no
// way to tell the game it happened otherwise
if (keyboard_check(vk_alt) and keyboard_check_pressed(vk_enter))
{
    if (global.borderless)
    {
        // debug: BORDERLESS was already on - the engine's native handling
        // just switched real exclusive fullscreen ON TOP of that (same
        // combo that was glitchy the other way around: BORDERLESS clicked
        // after an ALT+ENTER fullscreen). Instead of stacking the two,
        // immediately undo the native switch and drop BOTH back to plain
        // windowed, same as toggling BORDERLESS off from the menu would
        window_set_fullscreen(false);
        global.fullscreen = false;
        global.borderless = false;

        // debug: NOT scrApplyScreenScale() directly - that only resizes/
        // repositions the window, it never calls window_set_showborder(true)
        // to bring the border back (BORDERLESS hid it, nothing else restores
        // it). scrApplyBorderless(), with global.borderless already false
        // here, takes its own "restore windowed" branch which does both
        // (confirmed: calling scrApplyScreenScale() directly left the window
        // still borderless, just resized - a "borderless windowed" look
        // instead of a normal bordered window)
        scrApplyBorderless();
    }
    else
    {
        global.fullscreen = not global.fullscreen;
    }
    scrSaveSettingsCfg();
}

// debug: pausing is also allowed in the hub (rTitle), the scores section
// (rHighscores), and the Sun/Moon/Stars challenge rooms, not just real
// levels
if (canPause and not paused and (isLevel() or isRoom("rTitle") or isRoom("rHighscores") or isRoom("rSun") or isRoom("rMoon") or isRoom("rStars")) and instance_exists(oPlayer1) and not oPlayer1.dead)
{
    if (checkStartPressed())
    {
        paused = true;
        // debug: GAME SPEED (global.gameSpeedMult) scales room_speed, which
        // is a single engine-wide clock - the pause menu's own timers
        // (cursor blink, hover/scroll, rebind "..." flash) run on that same
        // clock, so a speed-hacked room made the menu itself crawl or
        // zip by. Force a flat 1x while paused; scrApplyGameSpeed() below
        // puts the chosen multiplier back on unpause
        room_speed = 30;
        instance_deactivate_all(true);
        instance_activate_object(oGamepad);
        instance_activate_object(oNAL);

        // debug: oDebugItemMenu needs to stay fully active through pause, not
        // just force-drawn/force-stepped - a deactivated instance can't be
        // reached through `with` at all (confirmed against the GameMaker
        // manual), so every `with (oDebugItemMenu) { ... }` elsewhere
        // (toggling settingsOpen on a keypress, the event_perform force-runs
        // that used to be here and in Draw_64.gml) was silently doing nothing
        // the entire time it was deactivated - not a drawing/gating bug, the
        // instance itself was just unreachable. Keeping it active like
        // oGamepad/oNAL above means its own Step/Draw/KeyPress just run
        // normally every frame, pause or not - no forcing needed anywhere.
        instance_activate_object(oDebugItemMenu);

        // debug: oGame's own Draw GUI event stops firing for good once this
        // deactivate/activate cycle happens - have oScreen take over drawing
        // the HUD/menu from here on, see oScreen/Draw_64.gml
        hudFallbackActive = true;

        // debug: music should stop while paused, not keep playing underneath
        // the menu - audio_pause_all()/resume_all() are the engine's own
        // built-ins, not the project's custom SS_ sound wrapper (SS_PauseSound
        // is a stub that always just returns false and never actually pauses
        // anything - checked its own source), but SS_LoopMusic plays music
        // through plain audio_play_sound() underneath, so the built-in
        // pause/resume still reaches it fine
        audio_pause_all();
    }
}
else if (paused)
{
    if (checkStartPressed())
    {
        paused = false;
        scrApplyGameSpeed(); // debug: put GAME SPEED's multiplier back now that the menu's own 1x lock (above) no longer applies
        instance_activate_all();
        audio_resume_all();

        // debug: requested - ESC should back out of either Settings panel
        // and unpause in one press, not leave it sitting open for next time
        // you pause
        oDebugItemMenu.gameSettingsOpen = false;
        oDebugItemMenu.modSettingsOpen = false;

        // debug: this used to leave rebindWaitingKey/Pad stuck at whatever
        // they were if a rebind was pending when ESC closed the menu this
        // way (as opposed to pressing F1/F2 again or clicking empty space,
        // which already reset it) - oDebugItemMenu's KeyPress_1 (Any Key)
        // event stays active through normal unpaused gameplay too, so a
        // stuck rebindWaitingKey silently captured the next ordinary key
        // the player pressed as a new hotkey binding (confirmed: this is
        // why SAVE STATE/LOAD STATE could end up bound to a movement key
        // and "fire by themselves" during normal play)
        oDebugItemMenu.rebindWaitingKey = -1;
        oDebugItemMenu.rebindWaitingPad = -1;
    }
    else if (checkBombPressed())
    {
        paused = false;
        scrApplyGameSpeed(); // debug: same 1x-while-paused restore as above (redundant with the room_goto below's own reapply, but keeps this branch consistent on its own)
        instance_activate_all();
        audio_resume_all();
        oDebugItemMenu.gameSettingsOpen = false;
        oDebugItemMenu.modSettingsOpen = false;
        oDebugItemMenu.rebindWaitingKey = -1;
        oDebugItemMenu.rebindWaitingPad = -1;
        if (global.debugLockedLevel != 0)
        {
            // restart straight back to the locked level - != 0, not > 0,
            // since Black Market/City of Gold use negative sentinels (see
            // scrDebugWarpToLevel)
            scrDebugWarpToLevel(global.debugLockedLevel);
        }
        else
        {
            // no level locked - restart to hub
            stopAllMusic();
            scrClearGlobals();
            global.titleStart = 2; // start at rope, not the "DEREK YU PRESENTS" splash
            // debug: same gap as the xTITLE exit and the instant-restart
            // shortcut - this restart never asked for locked items to be
            // reapplied in the hub at all
            global.debugReapplyLocks = true;
            room_goto(rTitle);
        }
    }
    else if (checkRopePressed())
    {
        // quit to desktop
        game_end();
    }
}
