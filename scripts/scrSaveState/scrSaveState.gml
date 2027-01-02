function scrSaveState() {
	// SAVE STATE - a practice-mode checkpoint, not a true engine savestate:
	// this GameMaker version has no game_save()/game_load() (those were only
	// ever in legacy GM8/Studio 1.x). Captures the player's position/
	// velocity/stats/held item, every enemy/item/treasure/pushable block/
	// door/trap/boulder in the room (scrSaveStateCaptureInstance()), and a
	// log of any terrain
	// destroyed since (scrTrackDestroyedTerrain()), plus the current room -
	// enough that LOAD STATE actually rewinds the room to this moment, not
	// just the player's position (per request - things done after saving
	// used to still show up after loading). Static room geometry itself
	// (the hundreds of wall/floor tiles that were never touched) is NOT
	// snapshotted - only logged destruction gets undone. scrLoadState()
	// only works back in this same room (see its own comment). Shared by
	// oDebugItemMenu's SAVE STATE row click and the global F8 hotkey
	// (oScreen/Step_2.gml) so both stay in sync
	if (not instance_exists(oPlayer1)) return;

	global.ssValid = true;

	// debug: NOT the GML room index - this project reuses the same room
	// resource (rLevel/rLevel2/rLevel3) across separate levels, regenerated
	// in place each time, so `room` never actually changes between two
	// different levels. oLevel itself is not persistent - a fresh instance
	// every level load - kept here just for display/reference, NOT as the
	// authority on "is this the same generation" anymore - see
	// global.ssGenerationId below for why
	global.ssLevelId = instance_exists(oLevel) ? oLevel.id : noone;
	// debug: second, independent signal on top of ssLevelId - global.currLevel
	// is this project's own depth counter (incremented in oPlayer1/Step_0.gml
	// whenever you actually move to a new level), already trusted everywhere
	// else in this codebase for "which level is this". Both have to match at
	// load time, not just one
	global.ssCurrLevel = global.currLevel;
	// debug: the ACTUAL "is this the same generation" check LOAD STATE
	// uses - see scrInit's own comment on global.ssGenerationId for why
	// oLevel.id alone isn't reliable (reused instance ids)
	global.ssSavedGenerationId = global.ssGenerationId;
	// debug: full snapshot of every global variable (scrSaveStateSnapshotGlobals's
	// own comment explains why) - reapplied by scrLoadStateCrossLevel()
	// before regenerating this level elsewhere, so the regeneration sees
	// the exact same run state it originally ran under
	global.ssGlobals = scrSaveStateSnapshotGlobals();
	// debug: lets LOAD STATE warp back to this level from somewhere else
	// entirely (scrLoadStateCrossLevel()) - ssLevelEffectiveSeed is the
	// exact value this level's terrain/entity generation actually ran on
	// (see scrInitLevel's own comment on why that's NOT just
	// global.debugSeed), and `room` is the actual GML room resource it
	// generated into (rLevel/rLevel2/rLevel3/rOlmec - which one depends on
	// a random roll made back at the PREVIOUS level's transition, so it
	// has to be captured directly rather than re-derived from the level
	// number)
	global.ssSeed = global.ssLevelEffectiveSeed;
	global.ssRoom = room;
	global.ssPlife = global.plife;
	global.ssBombs = global.bombs;
	global.ssRope = global.rope;
	global.ssMoney = global.money;
	global.ssKills = global.kills;

	// debug: per request, LOAD STATE restoring the music back to where it
	// was at save time, not wherever it's drifted to by the time you load -
	// global.currentMusicAsset/currentMusicInstance (playMusic.gml) track
	// whatever's actually playing right now. "ss"-prefixed so
	// scrSaveStateSnapshotGlobals() skips these - they're not part of the
	// global-state snapshot, just this save's own captured values
	global.ssMusicAsset = global.currentMusicAsset;
	global.ssMusicPosition = (global.currentMusicInstance != -1 and audio_is_playing(global.currentMusicInstance)) ? audio_sound_get_track_position(global.currentMusicInstance) : 0;

	// debug: fresh checkpoint - nothing's been destroyed relative to THIS
	// save yet, see scrTrackDestroyedTerrain() (called from
	// oExplosion/Collision_oSolid.gml and oMattockHit/Other_7.gml, the two
	// gameplay actions that destroy terrain) for where this list gets
	// appended to, and scrLoadState for where it gets restored
	global.ssDestroyedTerrain = [];

	// debug: SAVE STATE/LOAD STATE - "actually go back in time", not just
	// reset the player's position (per request: things done after saving -
	// enemies killed, items grabbed, blocks pushed - used to still be in
	// effect after loading). Snapshot every enemy/item/treasure/pushable
	// block currently in the room via scrSaveStateCaptureInstance() (see its
	// own comment); scrLoadState() destroys whatever's there THEN and
	// recreates exactly this. The player's own held item is excluded here -
	// ssHoldItemType below already tracks it separately, and it'd otherwise
	// get captured a second time as a loose ground item
	global.ssInstances = [];
	with (oEnemy) array_push(global.ssInstances, scrSaveStateCaptureInstance());
	with (oItem)
	{
	    if (id != oPlayer1.holdItem) array_push(global.ssInstances, scrSaveStateCaptureInstance());
	}
	with (oTreasure) array_push(global.ssInstances, scrSaveStateCaptureInstance());
	with (oMoveableSolid) array_push(global.ssInstances, scrSaveStateCaptureInstance());

	// debug: oMovingSolid - doors, smash/ceiling traps, boulders, dark
	// falls, thwomp traps. Olmec is ALSO part of this family but is
	// excluded here - see his own dedicated in-place restore below for why
	with (oMovingSolid)
	{
	    if (object_index != oOlmec) array_push(global.ssInstances, scrSaveStateCaptureInstance());
	}

	// debug: Olmec gets his own restore path instead of going through the
	// destroy-and-recreate sweep above - his Create event spawns 2 extra
	// clones on HARD MODE (see its own comment), so recreating 3 saved
	// Olmecs would cascade into 9. He doesn't spawn/despawn extra instances
	// mid-fight under normal play, so restoring his captured fields onto
	// the SAME still-alive instance (scrLoadState, matched by position in
	// this array) is both enough and safer than destroy+recreate
	global.ssOlmec = [];
	with (oOlmec) array_push(global.ssOlmec, scrSaveStateCaptureInstance());

	with (oPlayer1)
	{
	    global.ssX = x;
	    global.ssY = y;
	    global.ssXVel = xVel;
	    global.ssYVel = yVel;
	    global.ssFacing = facing;
	    global.ssHoldItemType = holdItem ? holdItem.type : "";
	}

	// debug: on-screen confirmation - its own dedicated timer, not
	// global.message/messageTimer (see scrInit()'s own comment on why)
	global.ssConfirmText = "STATE SAVED";
	global.ssConfirmColor = c_yellow;
	global.ssConfirmTimer = 100;
}
