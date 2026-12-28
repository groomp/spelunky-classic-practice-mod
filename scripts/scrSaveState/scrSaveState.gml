function scrSaveState() {
	// SAVE STATE - a practice-mode checkpoint, not a true engine savestate:
	// this GameMaker version has no game_save()/game_load() (those were only
	// ever in legacy GM8/Studio 1.x), and manually serializing every instance
	// in a procedurally-generated room (tiles, enemies, items, traps) is well
	// beyond a single feature here. Instead this captures the player's
	// position/velocity/stats/held item plus the current room, enough to
	// practice a specific jump/trick repeatedly - scrLoadState() only works
	// back in this same room (see its own comment). Shared by oDebugItemMenu's
	// SAVE STATE row click and the global F8 hotkey (oScreen/Step_2.gml) so
	// both stay in sync
	if (not instance_exists(oPlayer1)) return;

	global.ssValid = true;

	// debug: NOT the GML room index - this project reuses the same room
	// resource (rLevel/rLevel2/rLevel3) across separate levels, regenerated
	// in place each time, so `room` never actually changes between two
	// different levels (confirmed: this is the same reuse quirk documented
	// in oLevel/Create_0.gml's own comment on hudFallbackActive). oLevel
	// itself is not persistent - a fresh instance every level load - so its
	// instance id reliably fingerprints THIS specific level generation
	global.ssLevelId = instance_exists(oLevel) ? oLevel.id : noone;
	// debug: second, independent signal on top of ssLevelId - global.currLevel
	// is this project's own depth counter (incremented in oPlayer1/Step_0.gml
	// whenever you actually move to a new level), already trusted everywhere
	// else in this codebase for "which level is this". Both have to match at
	// load time, not just one
	global.ssCurrLevel = global.currLevel;
	global.ssPlife = global.plife;
	global.ssBombs = global.bombs;
	global.ssRope = global.rope;
	global.ssMoney = global.money;
	global.ssKills = global.kills;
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
