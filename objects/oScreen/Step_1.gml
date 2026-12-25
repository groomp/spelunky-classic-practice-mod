/// @description pause toggle

// debug: pausing is also allowed in the hub (rTitle) and the scores section
// (rHighscores), not just real levels
if (canPause and not paused and (isLevel() or isRoom("rTitle") or isRoom("rHighscores")) and instance_exists(oPlayer1) and not oPlayer1.dead)
{
    if (checkStartPressed())
    {
        paused = true;
        instance_deactivate_all(true);
        instance_activate_object(oGamepad);
        instance_activate_object(oNAL);

        // debug: oGame's own Draw GUI event stops firing for good once this
        // deactivate/activate cycle happens - have oScreen take over drawing
        // the HUD/menu from here on, see oScreen/Draw_64.gml
        hudFallbackActive = true;
    }
}
else if (paused)
{
    if (checkStartPressed())
    {
        paused = false;
        instance_activate_all();
    }
    else if (checkBombPressed())
    {
        paused = false;
        instance_activate_all();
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
            room_goto(rTitle);
        }
    }
    else if (checkRopePressed())
    {
        // quit to desktop
        game_end();
    }
}
