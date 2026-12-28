action_inherited();

if (not tempDebugLoggedEntry3)
{
    tempDebugLoggedEntry3 = true;
    show_debug_message("TEMPDEBUG3 oOlmec first step id=" + string(id) + " skipNatural=" + string(global.skipOlmecIntroNatural) + " hidden=" + string(global.olmecFixHidden) + " room_speed=" + string(room_speed) + " t=" + string(oGame.time));
}

// debug: Backspace warp requests skipping the intro, but it can't run until
// this instance (and oPlayer1) actually exist in the new room
if (global.skipOlmecIntro)
{
    global.skipOlmecIntro = false;
    scrSkipOlmecIntro();
}

// debug: room_speed=1000 (set inside scrSkipOlmecIntroNatural) compresses the
// whole hidden stretch into ~100ms of real wall-clock time - too short a
// burst for the GPU/monitor to reliably ever actually PRESENT a black-covered
// frame during it (confirmed via a user-recorded video: the debris/stomp
// sprites were visibly on screen the whole time despite TEMPDEBUG4 logging
// olmecFixHidden=true/room_speed=1000 throughout - so the game's own state
// was always correct, it just never got displayed). Covering a few frames at
// NORMAL speed before/after the fast part gives the black cover real
// wall-clock time to actually hit the screen, bracketing the racy burst
// instead of touching it
if (global.olmecFixEntryDelay > 0)
{
    global.olmecFixEntryDelay -= 1;
    if (global.olmecFixEntryDelay == 0)
    {
        scrSkipOlmecIntroNatural();
    }
}
else if (global.skipOlmecIntroNatural)
{
    global.skipOlmecIntroNatural = false;
    global.olmecFixHidden = true;
    global.olmecFixEntryDelay = 5;
}

if (global.olmecFixExitDelay > 0)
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
    instance_create(x, y-16, oOlmecSlam);
    y += 1;
    if (yVel < 0) yVel = -yVel * 0.8;
}

if (collision_point(x, y+64, oLava, 0, 0)) status = DROWNING;

if (collision_point(x, y-2, oLava, 0, 0))
{
    global.enemyKills[21] += 1;
    oFinalBoss.olmecDead = true;
    global.kills += 1;
    instance_destroy();
}

dist = distance_to_object(oPlayer1) + 32;


if (collision_rectangle(x, y-2, x+64, y+64, oPlayer1, 0, 0)) carryPlayer = true;
else carryPlayer = false;

if (status == START1)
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
    repeat(6)
    {
        instance_create(x+32+rand(0,32)-rand(0,32), y+14+rand(0,32)-rand(0,32), oPsychicCreate2);
    }
    instance_create(x+32, y+16, oYellowBall);
    instance_create(x+32, y+16, oYellowBall);
    instance_create(x+32, y+16, oYellowBall);
    playSound(global.sndPsychic);
    status = IDLE;
}
else if (status == RECOVER)
{
    if (isCollisionBottom(1))
    {
        playSound(global.sndThump);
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
        playSound(global.sndBigJump);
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
            // forces it to always IDLE, 0% spawn chance
            if (global.olmecNoSpawn or rand(1,2) == 1 or not oPlayer1.active) status = IDLE;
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

