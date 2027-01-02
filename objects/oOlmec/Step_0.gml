action_inherited();

if (not tempDebugLoggedEntry3)
{
    tempDebugLoggedEntry3 = true;
    show_debug_message("TEMPDEBUG3 oOlmec first step id=" + string(id) + " skipNatural=" + string(global.skipOlmecIntroNatural) + " hidden=" + string(global.olmecFixHidden) + " room_speed=" + string(room_speed) + " t=" + string(oGame.time));
}

// debug: HARD MODE's 3-Olmec fight - everything below is global, shared
// skip-request bookkeeping (global.skipOlmecIntro/skipOlmecIntroNatural/
// olmecFixEntryDelay), meant to be driven ONCE per frame. With 3 instances
// all running this same Step code, each one's Step used to independently
// decrement global.olmecFixEntryDelay - 3 decrements per frame instead of
// 1, burning through the "5 guaranteed real frames of black cover" in
// ~2 frames instead, which is likely exactly why that cover (already
// fragile - see its own comment below) wasn't lasting long enough to
// actually get displayed. Restrict this whole block to the one instance
// that's actually driving the intro - global.olmecMainOlmec, set once by
// the real (non-clone) instance's own Create_0.gml
if (id == global.olmecMainOlmec)
{
    // debug: Backspace warp requests skipping the intro, but it can't run
    // until this instance (and oPlayer1) actually exist in the new room
    if (global.skipOlmecIntro)
    {
        global.skipOlmecIntro = false;
        // debug: scrSkipOlmecIntro() itself restores a CLONEWAIT clone's
        // real position/visibility, for EVERY oOlmec instance its own
        // with(oOlmec) block touches (see its own comment) - not just
        // this one, so nothing extra is needed here
        scrSkipOlmecIntro();
    }

    // debug: room_speed=1000 (set inside scrSkipOlmecIntroNatural) compresses
    // the whole hidden stretch into ~100ms of real wall-clock time - too short
    // a burst for the GPU/monitor to reliably ever actually PRESENT a
    // black-covered frame during it (confirmed via a user-recorded video: the
    // debris/stomp sprites were visibly on screen the whole time despite
    // TEMPDEBUG4 logging olmecFixHidden=true/room_speed=1000 throughout - so
    // the game's own state was always correct, it just never got displayed).
    // Covering a few frames at NORMAL speed before/after the fast part gives
    // the black cover real wall-clock time to actually hit the screen,
    // bracketing the racy burst instead of touching it
    if (global.olmecFixEntryDelay > 0)
    {
        global.olmecFixEntryDelay -= 1;
        if (global.olmecFixEntryDelay == 0)
        {
            // debug: same as scrSkipOlmecIntro() above - scrSkipOlmecIntroNatural()
            // restores every instance's own CLONEWAIT state itself now
            scrSkipOlmecIntroNatural();
        }
    }
    else if (global.skipOlmecIntroNatural)
    {
        global.skipOlmecIntroNatural = false;
        global.olmecFixHidden = true;
        global.olmecFixEntryDelay = 5;
    }

    // debug: RANDOMIZER - per request, fixing "enemies ... shooting bullets
    // that will kill the player as soon as the animation finished" - the
    // 20 enemies scrInitLevel.gml adds to Olmec's level are deactivated at
    // spawn (global.randomizerFrozenEnemies) specifically so they can't act
    // at all while the player is helpless through the real intro/wake-up.
    // status reaching IDLE(0) or higher is the same "intro is actually
    // over" signal CLONEWAIT clones already use (START1/START2/CLONEWAIT
    // are all negative) - fires once (introEndedHandled), whether that
    // happened via the real, unskipped sequence or either skip script
    // (both set status=IDLE/BOUNCE directly)
    if (not introEndedHandled and status >= IDLE)
    {
        introEndedHandled = true;
        for (var _i = 0; _i < array_length(global.randomizerFrozenEnemies); _i += 1)
        {
            var _frozenId = global.randomizerFrozenEnemies[_i];
            if (instance_exists(_frozenId)) instance_activate_object(_frozenId);
        }
        global.randomizerFrozenEnemies = [];
    }
}

// debug: HARD MODE's 3-Olmec fight - same shared-global multi-instance
// decrement issue as the entry-delay block above, same fix
if (id == global.olmecMainOlmec and global.olmecFixExitDelay > 0)
{
    global.olmecFixExitDelay -= 1;
    if (global.olmecFixExitDelay == 0)
    {
        global.olmecFixHidden = false;
    }
}

if (global.olmecFixHidden != _dbgPrevHidden)
{
    show_debug_message("TEMPDEBUG4 hidden changed " + string(_dbgPrevHidden) + "->" + string(global.olmecFixHidden) + " t=" + string(oGame.time) + " status=" + string(status));
    _dbgPrevHidden = global.olmecFixHidden;
}
if (room_speed != _dbgPrevSpeed)
{
    show_debug_message("TEMPDEBUG4 room_speed changed " + string(_dbgPrevSpeed) + "->" + string(room_speed) + " t=" + string(oGame.time) + " status=" + string(status));
    _dbgPrevSpeed = room_speed;
}
if (instance_exists(oPlayer1) and oPlayer1.active != _dbgPrevActive)
{
    show_debug_message("TEMPDEBUG4 oPlayer1.active changed " + string(_dbgPrevActive) + "->" + string(oPlayer1.active) + " t=" + string(oGame.time) + " status=" + string(status));
    _dbgPrevActive = oPlayer1.active;
}

if (carryPlayer or collision_rectangle(x-1, y, x+66, y+62, oPlayer1, 0, 0))
{
    oPlayer1.x += xVel;
    oPlayer1.y += yVel;
}
moveTo(xVel,yVel);

if (yVel < 6)
{
    yVel += myGrav;
}
    
if (isCollisionTop(1))
{
    // debug: HARD MODE's 3-Olmec fight - per request, fixing the loud
    // repeating noise from multiple Olmecs jittering on top of each
    // other. This used to spawn a brand new oOlmecSlam (which plays
    // sndSlam, unconditionally, in its own Create) EVERY SINGLE STEP
    // isCollisionTop(1) stayed true - two Olmec bodies jammed/jittering
    // against each other can hold that true for many consecutive steps,
    // machine-gunning the sound. A plain edge-detect flag (reset the
    // instant isCollisionTop reads false for even one frame) turned out
    // not to be enough - real jitter oscillates true/false rapidly, so
    // the flag kept re-arming almost immediately and the sound kept
    // firing anyway. topBumpCooldown is a real TIME-based cooldown
    // instead - once tripped, nothing re-triggers it for a stretch of
    // steps regardless of how fast isCollisionTop flickers in between
    if (topBumpCooldown <= 0)
    {
        instance_create(x, y-16, oOlmecSlam);
        topBumpCooldown = 15;
    }
    y += 1;
    if (yVel < 0) yVel = -yVel * 0.8;
}
if (topBumpCooldown > 0) topBumpCooldown -= 1;

if (collision_point(x, y+64, oLava, 0, 0)) status = DROWNING;

if (collision_point(x, y-2, oLava, 0, 0))
{
    global.enemyKills[21] += 1;
    global.kills += 1;
    // debug: HARD MODE's 3-Olmec fight - instance_number counts this
    // instance too, so ==1 means this is the last one standing. Only open
    // the door once every Olmec is dead, not after the first of three
    if (instance_number(oOlmec) == 1) oFinalBoss.olmecDead = true;
    instance_destroy();
}

dist = distance_to_object(oPlayer1) + 32;


if (collision_rectangle(x, y-2, x+64, y+64, oPlayer1, 0, 0)) carryPlayer = true;
else carryPlayer = false;

if (status == CLONEWAIT)
{
    // debug: see Create_0.gml's own comment - wait here, invisible and
    // parked off in the void, until the intro-driving instance
    // (global.olmecMainOlmec) finishes its wake-up sequence (status
    // reaches IDLE(0) or later - START1/START2/CLONEWAIT are all negative,
    // so ">= IDLE" is a clean "intro is over" check). Falls back to
    // revealing immediately if that instance is ever gone (shouldn't
    // happen this early, but never leave a clone stuck hidden forever)
    if (not instance_exists(global.olmecMainOlmec) or global.olmecMainOlmec.status >= IDLE)
    {
        show_debug_message("TEMPDEBUG5 oOlmec CLONEWAIT reveal id=" + string(id) + " mainExists=" + string(instance_exists(global.olmecMainOlmec)) + " mainStatus=" + (instance_exists(global.olmecMainOlmec) ? string(global.olmecMainOlmec.status) : "n/a") + " t=" + string(oGame.time));
        x = cloneTargetX;
        y = cloneTargetY;
        visible = true;
        // debug: this instance's own sprite_index has sat untouched at its
        // Create-time default (sOlmecStart1, the pre-awake stone look) the
        // whole time it was hidden in CLONEWAIT - none of the real intro's
        // sprite-swapping Alarms ever ran for it, on purpose. Set the real
        // awake look explicitly here, same as modRandomizer's own IDLE-skip
        // branch in Create_0.gml does, or it'd reveal active (status=IDLE)
        // but still visually in the dormant stone pose
        sprite_index = sOlmec;
        status = IDLE;
        counter = rand(40, 100);
    }
}
else if (status == START1)
{
    if (__view_get( e__VW.XView, 0 ) < 176) __view_set( e__VW.XView, 0, __view_get( e__VW.XView, 0 ) + (2) );
    else
    {
        alarm[1] = 100;
        status = START2;
    }
    
    if (isCollisionBottom(1))
        yVel = 0;
}
else if (status == START2)
{   
    if (isCollisionBottom(1))
        yVel = 0;
}
else if (status == IDLE)
{
    if (counter > 0) counter -= 1;
    if (counter == 0) status = BOUNCE;
    
    if (isCollisionBottom(1))
    {
        yVel = 0;
    }
    
    toggle = true;
}
else if (status == CREATE)
{
    // debug: HARD MODE - more enemies per attack, per request (double the
    // psychic debris, double the yellow balls)
    repeat(global.hardMode ? 12 : 6)
    {
        // debug: HARD MODE's 3-Olmec fight - oPsychicCreate2's own Create
        // event aims itself at "oOlmec.x/y" via plain dot-access, which
        // only ever resolves to ONE Olmec (the lowest instance id) no
        // matter which of the 3 actually fired. Recompute dir using THIS
        // Olmec's position right after creating it, overriding that
        var _debris = instance_create(x+32+rand(0,32)-rand(0,32), y+14+rand(0,32)-rand(0,32), oPsychicCreate2);
        _debris.dir = point_direction(_debris.x, _debris.y, x+32, y+16);
    }
    repeat(global.hardMode ? 6 : 3)
    {
        instance_create(x+32, y+16, oYellowBall);
    }
    playSound(global.sndPsychic);
    status = IDLE;
}
else if (status == RECOVER)
{
    if (isCollisionBottom(1))
    {
        // debug: HARD MODE's 3-Olmec fight - per request, fixing the loud
        // repeating noise from multiple Olmecs jittering on top of each
        // other. Guard this the same way DROWNING's sndFlame already does
        // below, instead of assuming this status transition only ever
        // fires once - overlapping Olmec bodies can make isCollisionBottom
        // flicker rapidly as each one's own solid collision resolution
        // fights the other's, retriggering this several times a second
        if (not SS_IsSoundPlaying(global.sndThump)) playSound(global.sndThump);
        status = IDLE;
        xVel = 0;
        yVel = 0;
        counter = rand(40,100);
    }
    else
    {
        if (counter > 1) counter -= 1;
        else if (counter == 1)
        {
            if (oPlayer1.x < x) xVel = -0.25;
            else if (oPlayer1.x > x+64) xVel = 0.25;
            else xVel = 0;
            counter -= 1;
        }
        else
        {
            if (xVel < 0 and toggle) xVel -= 0.25;
            else if (xVel < 0 and not toggle) xVel += 0.25;
            if (xVel > 0 and toggle) xVel += 0.25;
            else if (xVel > 0 and not toggle) xVel -= 0.25;
            if (xVel <= -2 or xVel >= 2) toggle = not toggle;
        }

        if ((not oPlayer1.active and yVel >= 0) or
            (oPlayer1.y > y and abs(oPlayer1.x - (x+32)) < 32 and xVel > -1))
        {
            status = PREPARE;
            yVel = 0;
            xVel = 0;
            myGrav = 0;
            counter = 20;
        }
    }
}
else if (status == BOUNCE)
{
    if (isCollisionBottom(1))
    {
        yVel = -4;
    }
    else
    {
        counter = 10;
        status = RECOVER;
        // debug: same jitter-retrigger guard as RECOVER's sndThump above
        if (not SS_IsSoundPlaying(global.sndBigJump)) playSound(global.sndBigJump);
    }
}
else if (status == PREPARE)
{
    if (counter > 0) counter -= 1;
    else
    {
        yVel = 5;
        myGrav = 0.2;
        status = SLAM;
        slammed = false;
    }
}
else if (status == SLAM)
{
    carryPlayer = false;
    if (isCollisionBottom(1))
    {
        if (not slammed)
        {
            instance_create(x, y+64, oOlmecSlam);
            slammed = true;
            scrShake(5);
        }
        else
        {
            // debug: mod - OLMEC STOMP SPAWNS toggle (oDebugItemMenu's Mod
            // Settings). Normally a 50/50 chance (rand(1,2)==1) between
            // IDLE and CREATE (CREATE spawns the yellow psychic balls/
            // enemies, see status==CREATE above) - global.olmecNoSpawn
            // forces it to always IDLE, 0% spawn chance. HARD MODE forces
            // the opposite - always CREATE, 100% spawn chance - per
            // request, but olmecNoSpawn/an inactive player still win out
            // over that
            if (global.olmecNoSpawn or not oPlayer1.active) status = IDLE;
            else if (global.hardMode) status = CREATE;
            else if (rand(1,2) == 1) status = IDLE;
            else status = CREATE;
            xVel = 0;
            yVel = 0;
            counter = 60;
            if (not oPlayer1.active) alarm[5] = 50;
        }
    }
}
else if (status == DROWNING)
{
    xVel = 0;
    yVel = 0.1;
    myGrav = 0;
    scrShake(10);
    if (not SS_IsSoundPlaying(global.sndFlame)) playSound(global.sndFlame);
}

if (isCollisionTop(1))
    yVel = 1;
if (isCollisionLeft(1) or isCollisionRight(1))
{
    xVel = -xVel;
}

if (isCollisionSolid())
  y -= 2;

