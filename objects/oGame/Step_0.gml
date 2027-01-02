script_execute(gameStepEvent,0,0,0,0,0);
if (not instance_exists(oXMarket)) global.udjatBlink = false;
else
{
    with oPlayer1
    {
        dm = distance_to_object(oXMarket);
        if (dm < 4) dm = 4;
        if (oGame.alarm[2] < 1 or dm < oGame.alarm[2]) oGame.alarm[2] = dm;
    }
}

if (global.gameStart and instance_exists(oCharacter) and isLevel())
{
    if (not oCharacter.dead)
    {
        // debug: GAME SPEED mod (scrApplyGameSpeed) changes the LIVE
        // room_speed to speed up/slow down the engine - adding that same
        // live value here double-counts the multiplier (fewer/more Step
        // events happen per real second AND each one added a bigger/
        // smaller amount), so the recorded time scaled roughly with the
        // SQUARE of the speed multiplier instead of linearly (confirmed:
        // "in 0.5 engine speed a level that was 6s only counts as 3s" -
        // should show the same simulated time regardless of GAME SPEED,
        // not a warped fraction of it). Always add the fixed 30 baseline
        // instead - same value this project's normal room_speed already
        // is, so this is a no-op change at the default 1X speed
        global.time += 30;
        global.xtime += 30;
    }
}

// GHOST
if (instance_exists(oPlayer1))
{
    if (isLevel() and not isRoom("rOlmec") and not isRoom("rLoadLevel") and global.currLevel > 1 and
        not global.hasCrown and global.xtime > 120000 and
        oPlayer1.sprite_index != sPExit and oPlayer1.sprite_index != sDamselExit)
    {
        if (not oLevel.musicFade)
        {
            oLevel.musicFade = true;
            global.message = "A CHILL RUNS UP YOUR SPINE...";
            global.message2 = "LET'S GET OUT OF HERE!";
            global.messageTimer = 200;
        }
    }
    
    if (isLevel() and not isRoom("rOlmec") and not isRoom("rLoadLevel") and global.currLevel > 1 and
        not global.hasCrown and global.xtime > 150000 and not global.ghostExists and
        oPlayer1.sprite_index != sPExit and oPlayer1.sprite_index != sDamselExit)
    {
        if (oPlayer1.x > room_width / 2) instance_create(__view_get( e__VW.XView, 0 )+__view_get( e__VW.WView, 0 )+8, __view_get( e__VW.YView, 0 )+floor(__view_get( e__VW.HView, 0 ) / 2), oGhost);
        else instance_create(__view_get( e__VW.XView, 0 )-32,  __view_get( e__VW.YView, 0 )+floor(__view_get( e__VW.HView, 0 ) / 2), oGhost);
        global.ghostExists = true;
    }
}

if (global.checkWater)
{
    global.waterCounter = 0;
    with oWater
    {
        // if (y > view_yview[0]-32 and y < view_yview[0] + view_hview[0]+32 and not isRoom("rOlmec"))
        if (not isRoom("rOlmec"))
        {
            if ((!isRoom("rLoadLevel") and y < 512) or isRoom("rLoadLevel"))
            {
        
            instance_activate_region(x-16, y-16, 48, 48, true);
        
            if (not collision_point(x, y-16, oSolid, 0, 0) and not collision_point(x, y-16, oWater, 0, 0))
            {
                if (type == "Lava") sprite_index = sLavaTop;
                else sprite_index = sWaterTop;
            }
            
            obj = instance_place(x-16, y, oWater);
            if (instance_exists(obj))
            {
                if (obj.sprite_index == sWaterTop or obj.sprite_index == sLavaTop)
                {
                    if (type == "Lava") sprite_index = sLavaTop;
                    else sprite_index = sWaterTop;
                }
            }
            
            obj = instance_place(x+16, y, oWater);
            if (instance_exists(obj))
            {
                if (obj.sprite_index == sWaterTop or obj.sprite_index == sLavaTop)
                {
                    if (type == "Lava") sprite_index = sLavaTop;
                    else sprite_index = sWaterTop;
                }
            }
            
            if ((not collision_point(x-16, y, oSolid, 0, 0) and not collision_point(x-16, y, oWater, 0, 0)) or
                (not collision_point(x+16, y, oSolid, 0, 0) and not collision_point(x+16, y, oWater, 0, 0)) or
                (not collision_point(x, y+16, oSolid, 0, 0) and not collision_point(x, y+16, oWater, 0, 0))) 
            {
                instance_destroy();
                global.waterCounter += 1;
            }
            
            global.waterLoopSafety += 1;
            if (global.waterLoopSafety > 100000) global.checkWater = false;
            
            }
        }
    }
    
    if (global.waterCounter == 0) global.checkWater = false;
}
else
{
    global.waterLoopSafety = 0;
}

// game over
if (instance_exists(oPlayer1))
{
    if (oPlayer1.dead)
    {
        // debug: locked items should only be regranted on a death respawn,
        // not on normal level-to-level progression - but oPlayer1.dead stays
        // true for the whole game-over screen (until you continue on to
        // rHighscores), and this ran every single one of those frames, not
        // just the frame death started. Each time, it re-armed
        // debugReapplyLocks, which oDebugItemMenu's End Step consumed by
        // re-granting a BRAND NEW instance of every locked item (e.g. a
        // fresh Teleporter, cost=10000) - which oPlayer1's own Step then
        // immediately "bought" again (scrStealItem(), since holdItem.cost>0),
        // replaying its pickup sound, forever, until the room finally
        // changed. Only set it on the dead edge instead.
        if (not wasDead) global.debugReapplyLocks = true;
        wasDead = true;

        // debug: Mod Settings' SHOW GAME OVER toggle (global.showGameOver) -
        // OFF skips the whole game-over screen and instantly restarts
        // instead. With a level locked (!= 0, not > 0, since Black Market/
        // City of Gold use negative sentinels - see scrDebugWarpToLevel),
        // back into that pinned WARP level. With NO level locked, straight
        // to the hub - NOT a fresh regeneration of the level you just died
        // on (confirmed: that's not what "instant restart" should mean for
        // an ordinary unlocked death, it just kept dumping you back into a
        // new 1-1 instead of actually ending the run). ON (default) always
        // falls through to the normal game-over screen
        if (not global.showGameOver)
        {
            if (global.debugLockedLevel != 0)
            {
                show_debug_message("INSTANT RESTART: dying oPlayer1 id=" + string(oPlayer1.id) + " warping to level " + string(global.debugLockedLevel));
                scrDebugWarpToLevel(global.debugLockedLevel);
            }
            else
            {
                show_debug_message("INSTANT RESTART: dying oPlayer1 id=" + string(oPlayer1.id) + " no level locked, going to hub");
                stopAllMusic();
                scrClearGlobals();
                global.titleStart = 2; // start at rope, not the "DEREK YU PRESENTS" splash
                room_goto(rTitle);
            }
        }
        else if (drawStatus == 0)
        {
            alarm[0] = 50;
            drawStatus += 1;
        }
        if (drawStatus > 2)
        {
            moneyDiff = global.money - moneyCount;
            if (moneyDiff > 1000)
                moneyCount += 1000;
            else if (moneyDiff > 100)
                moneyCount += 100;
            else
                moneyCount += moneyDiff;
       }
    }
    else
    {
        wasDead = false;
    }
}

