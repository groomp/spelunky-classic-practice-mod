function scrLoadStateCrossLevel() {
	//
	// scrLoadStateCrossLevel()
	//
	// LOAD STATE, called from scrLoadState() when you're not currently in
	// the level that was saved. Regenerates that level from scratch via the
	// exact seed scrSaveState() captured (global.ssSeed/ssRoom) - since
	// this project's level generation is fully seeded (see scrInitLevel's
	// own comment), forcing the same seed into the same room resource
	// reproduces the identical terrain layout. The actual state restore
	// (terrain/entities/player) can't happen here, though - the new room's
	// instances don't exist until it finishes loading. So this just sets
	// global.ssPendingCrossLevelLoad and warps; oGame/Create_0.gml (which
	// already runs scrInitLevel() to build every level, including this
	// regenerated one) checks that flag right after and calls scrLoadState()
	// a second time to finish the job, now that oLevel/oPlayer1/everything
	// else actually exists in the right place.
	//
	// First, put back EVERY global variable the way it was at the moment
	// of the save (scrSaveStateSnapshotGlobals's own comment explains why
	// this is necessary, not just nice-to-have - generation branches on a
	// lot more than the seed). This also puts back that moment's own
	// debugSeedLocked/debugSeed, which the forced override right below
	// then deliberately overrides ON TOP OF - oGame's hook pulls the
	// snapshot's OWN values for just those two back again afterward, once
	// generation is done, undoing this override (global.ssGlobals is still
	// sitting there holding them)
	var _names = variable_struct_get_names(global.ssGlobals);
	for (var i = 0; i < array_length(_names); i++)
	{
	    variable_instance_set(global, _names[i], variable_struct_get(global.ssGlobals, _names[i]));
	}

	// Forces SEED LOCK on so scrInitLevel() takes its "reapply this exact
	// seed" branch. That branch computes random_set_seed(debugSeed +
	// currLevel) - an offset added only at that call, so debugSeed itself
	// has to be pre-subtracted by currLevel here, otherwise the locked
	// branch would add currLevel a SECOND time on top of ssSeed (which is
	// already the final effective value, not a pre-offset base - see
	// scrInitLevel's and scrSaveState's own comments) and reseed to the
	// wrong value
	global.currLevel = global.ssCurrLevel;
	global.debugSeedLocked = true;
	global.debugSeed = global.ssSeed - global.currLevel;
	global.gameStart = true;
	global.ssPendingCrossLevelLoad = true;

	stopAllMusic();
	if (instance_exists(oScreen))
	{
	    // debug: same "land fully active, never stuck mid-pause" reset
	    // scrDebugWarpToLevel() does for its own direct room_goto warps
	    oScreen.paused = false;
	    instance_activate_all();
	}

	// debug: room_goto() to the room you're ALREADY in is a silent no-op
	// in GameMaker - confirmed bug report: re-warping into the same level
	// NUMBER (1-1 -> 1-1 again) stays in the exact same ROOM RESOURCE
	// (rLevel), so if that fresh warp is what you're loading back out of,
	// global.ssRoom equals `room` here and a plain room_goto would do
	// nothing at all - nothing would regenerate, and scrLoadState() would
	// silently fall through to restoring positions into whatever's
	// currently loaded instead. room_restart() is the correct call for
	// "reload the room I'm already in"
	if (global.ssRoom == room) room_restart();
	else room_goto(global.ssRoom);
}
