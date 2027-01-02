function scrSkipOlmecIntroNatural() {
    // debug: never touches Olmec's x/y and never hand-destroys any floor
    // tile - his real room-placed start position (304, 496) already sits
    // exactly flush on the intact floor (bb lands exactly at y=560, where
    // the real floor begins), so there's no "landing spot" to compute or
    // teleport to at all. He's never meant to have a gap cut under him -
    // real play just bounces him on the ordinary, unbroken floor the whole
    // fight (that invented gap was the actual source of both the specks bug
    // and the collision-wedge slide/snap bugs).
    //
    // Alarm_1 -> 2 -> 3 -> 4 -> 6 are purely cosmetic (sprite swaps, debris,
    // worship-statue -> live enemy conversion, sounds) - none of them touch
    // position. Real play schedules them 50 frames apart so the cutscene
    // reads as a dramatic wake-up; a debug skip has no reason to make you
    // sit through that, so fire the whole chain in this one frame instead
    // of letting each alarm schedule the next with a real delay
    if (not instance_exists(oOlmec)) return;
    if (not instance_exists(oPlayer1)) return;

    with (oOlmec)
    {
        // debug: HARD MODE's 3-Olmec fight - capture this BEFORE anything
        // below changes status. A CLONEWAIT clone (see oOlmec Create_0.gml)
        // is the only oOlmec ever invisible, parked off at (-1000,-1000) -
        // this with-block runs for EVERY oOlmec instance, so each one needs
        // its own check, not just whichever instance happened to call this
        var _wasCloneWaiting = not visible;

        // debug: global.olmecFixHidden is already true by the time this runs
        // (the oOlmec/Step_0.gml hook sets it, then waits a few guaranteed-
        // normal-speed frames before calling this, so the cover has real
        // wall-clock time to actually hit the display before anything speeds
        // up underneath it - see that file's comment). room_speed itself
        // still needs to flip here, immediately before firing the alarms
        // below - Alarm_1/2/3 each play sndThump and Alarm_4 plays
        // sndBigJump+sndAlert, all via playSound(), which only checks
        // global.olmecFixHidden (already true) at call time
        room_speed = 1000;

        // debug: moveTo() (scripts/moveTo/moveTo.gml) decides whether to
        // round a fractional xVel up or down based on "oGame.time mod
        // round(1/xVelFrac)" - the ABSOLUTE, session-wide frame counter,
        // never reset per room. Real play burns exactly 334 frames of real
        // alarm-chain waiting (88 camera pan + 100 + 50 + 50 + 50) between
        // room entry and Alarm_4 firing BOUNCE; this skip burns 0. Without
        // this, oGame.time has a different value (different parity) at the
        // same point in the sequence, so the RECOVER drift's 0.25-per-frame
        // rounding lands on different pixels than real play - confirmed via
        // TEMPDEBUG logging: real play reached BOUNCE at oGame.time=336
        // from an entry time of 2 (delta 334), landing SLAM at x=280; this
        // skip reached BOUNCE at oGame.time=2 (delta 0), landing at x=284.
        // Advancing oGame.time by the same 334 the real wait would have
        // consumed re-aligns the parity, making the landing pixel-identical
        oGame.time += 334;

        // debug: each of these schedules the next one 50 (or 20) frames out
        // as its own last step - clear that timer right after manually
        // firing it, or the engine's normal countdown fires the same alarm
        // a second time later on, duplicating debris/sounds/conversions
        event_perform(ev_alarm, 1);
        alarm[1] = -1;
        event_perform(ev_alarm, 2);
        alarm[2] = -1;
        event_perform(ev_alarm, 3);
        alarm[3] = -1;
        event_perform(ev_alarm, 4);
        alarm[4] = -1;
        // debug: skipped Alarm_6 (it just converts oCavemanWorship into a
        // live oCaveman) - the converted one isn't landing in the right
        // spot through this skip path, so just remove the statue instead
        with (oCavemanWorship) instance_destroy();

        // debug: status never passed through START1 (its only job was
        // panning XView 0 -> 176 over real frames, 2px at a time, then
        // handing off to START2) - jump straight to where that pan was
        // always going instead of leaving XView wherever the room loaded
        // it. Object/HBorder/VBorder are left as Create_0 set them
        // (Object=this specific instance's id, zero border) - that's the
        // real intro camera, locked tight on Olmec, and switching it to
        // follow oPlayer1 here
        // instead just points the camera at the player's side of the room
        // while Olmec correctly bounces somewhere else off-screen
        __view_set( e__VW.XView, 0, 176 );

        // debug: Alarm_5 is NOT fired here, on purpose - real play leaves
        // oPlayer1.active false until he's landed a real first slam (the
        // SLAM branch itself schedules alarm[5]=50 once that happens). That
        // automatic first slam is also what actually carves the gap
        // (oOlmecSlam's Collision_oSolid destroys whatever tile it lands
        // on) - it only triggers because oPlayer1 isn't active yet (see the
        // "not oPlayer1.active and yVel >= 0" fallback in oOlmec/Step_0.gml's
        // RECOVER branch). Activating the player early, like this used to,
        // skips that first slam entirely and he just hovers forever with no
        // gap ever cut
        //
        // debug: tried manually fast-forwarding this ~100-frame stretch by
        // calling event_perform(ev_step) in a loop - broke position, because
        // oOlmecSlam's gap-carving happens in its Collision_oSolid EVENT,
        // which only ever fires from the engine's own real per-frame
        // collision pass, never from a manually-invoked step. So instead of
        // simulating it, let it run for real (same code path already proven
        // pixel-perfect) but drastically speed up the engine itself for just
        // this stretch (room_speed, set above) - Alarm_5 (the control
        // handoff) restores it the instant it fires. The sped-up stretch
        // also reads as a jarring blur even at this rate - global.
        // olmecFixHidden (also set above) covers it with a plain black
        // screen (oScreen/Draw_64.gml) and is playSound()'s sole mute gate,
        // both cleared by that same Alarm_5

        // debug: HARD MODE's 3-Olmec fight - this script never touches x/y
        // (see its own top comment) since real Olmec's room-placed start is
        // already flush on the floor, but a CLONEWAIT clone (_wasCloneWaiting,
        // captured at the top) is a very different story - it's still sitting
        // at (-1000,-1000) and nothing above ever moves it off of that.
        // Restore its real target position and reveal it now that status is
        // no longer CLONEWAIT
        if (_wasCloneWaiting)
        {
            x = cloneTargetX;
            y = cloneTargetY;
            visible = true;
        }
    }
}
