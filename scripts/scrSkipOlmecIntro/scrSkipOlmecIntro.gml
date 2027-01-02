function scrSkipOlmecIntro() {
	// debug: skip past Olmec's intro cutscene (camera pan + wake-up animation)

	if (not instance_exists(oOlmec)) return;

	// the intro alarms we skip also convert the idle worship statues into live
	// enemies (normally Alarm_1 for the hawkman, Alarm_6 for the caveman) -
	// replicate that here, BEFORE Olmec's own position shifts below, so the
	// hawkman doesn't spawn directly inside Olmec's new (shifted) collision
	// box and get instantly crushed
	with (oHawkmanWorship)
	{
	    // debug: spawn it already stunned and grounded well clear of Olmec's
	    // new position/gap (tile 15 = x 240) instead of giving it a real throw
	    // velocity - the physics-based throw kept getting it crushed once
	    // Olmec's own position/gap landed nearby
	    obj = instance_create(240, 544, oHawkman);
	    with (obj)
	    {
	        status = 98;
	        hp = 1;
	        xVel = 0;
	        yVel = 0;
	        counter = 300;
	    }
	    instance_destroy();
	}
	with (oCavemanWorship)
	{
	    instance_destroy();
	}

	with (oOlmec)
	{
	    // debug: HARD MODE's 3-Olmec fight - capture this BEFORE anything
	    // below overwrites status/visible. A CLONEWAIT clone (see oOlmec
	    // Create_0.gml) is the only oOlmec ever invisible, parked off at
	    // (-1000,-1000) - this with-block runs for EVERY oOlmec instance,
	    // so each one (not just whichever instance happened to call this
	    // script) needs to restore its own real position when forced out
	    // of CLONEWAIT below
	    var _wasCloneWaiting = not visible;
	    alarm[1] = -1;
	    alarm[2] = -1;
	    alarm[3] = -1;
	    alarm[4] = -1;
	    alarm[6] = -1;
	    sprite_index = sOlmec;
	    // debug: apply the same end-state oOlmec/Alarm_5 normally sets once the
	    // first bounce/recover/prepare/slam cycle lands - jumping straight here
	    // instead of waiting for it to play out is the whole point of the skip
	    __view_set( e__VW.HBorder, 0, 128 );
	    __view_set( e__VW.VBorder, 0, 64 );
	    __view_set( e__VW.XView, 0, 0 );
	    __view_set( e__VW.Object, 0, oPlayer1 );
	    status = IDLE;
	    counter = 100;

	    // debug: the real stomp drops Olmec one tile down and one-and-a-half
	    // tiles to the left, breaking a 5-tile-wide gap (his 4-tile body
	    // centered in it with a half-tile margin on each side) - leaving the
	    // tile under his NEW feet position intact so he doesn't fall through
	    var _oldFeetY = y + 64;
	    var _x0 = x;
	    x -= 24;
	    y += 16;
	    with (oSolid)
	    {
	        if (y == _oldFeetY and x >= _x0 - 32 and x < _x0 + 48) instance_destroy();
	    }

	    // debug: teleporting straight to this spot (instead of actually
	    // falling into it) skips the gradual collision resolution a real
	    // landing gets for free - his collision bottom sits flush against
	    // the floor tile's top edge here, and since isCollisionLeft/Right
	    // use precise pixel masks (not just the tile's nominal box), an
	    // ornate floor sprite variant (gold/big/notched, re-rolled random
	    // each visit by oTemple's own Create event) can poke a couple
	    // pixels further than a plain tile and wedge him into it. Resolve
	    // that right now, instantly and invisibly, instead of letting the
	    // Step event's normal 1px/frame wall-bump correction visibly slide
	    // him clear of it over many frames once the fight is already moving
	    var _unwedgeGuard = 0;
	    while ((isCollisionLeft(1) or isCollisionRight(1)) and _unwedgeGuard < 32)
	    {
	        if (isCollisionLeft(1)) x += 1;
	        if (isCollisionRight(1)) x -= 1;
	        _unwedgeGuard += 1;
	    }

	    // debug: HARD MODE's 3-Olmec fight - override the generic shift
	    // above for a clone that was still waiting (_wasCloneWaiting,
	    // captured at the top) - it was never really at _x0/_oldFeetY in
	    // the first place (that's the main Olmec's own pre-shift spot),
	    // it was at (-1000,-1000). Restore its actual intended position
	    // and reveal it, since nothing else will now that status is no
	    // longer CLONEWAIT
	    if (_wasCloneWaiting)
	    {
	        x = cloneTargetX;
	        y = cloneTargetY;
	        visible = true;
	    }
	}
	oPlayer1.active = true;
	playMusic(global.musBoss, true);

	// debug: gems/debris both ruled out - log EVERY instance sitting in and
	// around the gap, whatever it is, so we can see exactly what's there.
	// remove once diagnosed
	show_debug_message("SKIP INTRO: scanning gap area for stray instances");
	with (all)
	{
	    if (x >= _x0 - 80 and x < _x0 + 112 and y >= _oldFeetY - 48 and y < _oldFeetY + 48)
	    {
	        show_debug_message("  " + object_get_name(object_index) + " id=" + string(id) + " at (" + string(x) + "," + string(y) + ") depth=" + string(depth) + " sprite=" + (sprite_index == -1 ? "none" : sprite_get_name(sprite_index)) + " visible=" + string(visible) + " solid=" + string(solid));
	    }
	}
}
