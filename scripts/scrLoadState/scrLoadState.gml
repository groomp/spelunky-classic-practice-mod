function scrLoadState() {
	// LOAD STATE - restores the scrSaveState() checkpoint above. Only enabled
	// in the same room it was saved in (see scrSaveState's own comment for
	// why this isn't a full room/level restore) - loading into a different
	// room could land the saved x/y inside solid ground or outside that
	// room's own procedurally-generated layout. Shared by oDebugItemMenu's
	// LOAD STATE row click and the global F9 hotkey (oScreen/Step_2.gml)
	if (not instance_exists(oPlayer1)) return;

	if (not global.ssValid)
	{
	    global.ssConfirmText = "NO STATE SAVED!";
	    global.ssConfirmColor = c_red;
	    global.ssConfirmTimer = 100;
	    return;
	}
	if (not instance_exists(oLevel) or oLevel.id != global.ssLevelId or global.currLevel != global.ssCurrLevel)
	{
	    global.ssConfirmText = "CAN'T LOAD! DIFFERENT LEVEL!";
	    global.ssConfirmColor = c_red;
	    global.ssConfirmTimer = 100;
	    return;
	}

	global.plife = global.ssPlife;
	global.bombs = global.ssBombs;
	global.rope = global.ssRope;
	global.money = global.ssMoney;
	global.kills = global.ssKills;
	with (oPlayer1)
	{
	    x = global.ssX;
	    y = global.ssY;
	    xVel = global.ssXVel;
	    yVel = global.ssYVel;
	    facing = global.ssFacing;
	    dead = false;
	    active = true;
	    visible = true;
	    stunned = false;

	    // debug: scrHoldItem() always instance_create()s a brand new item
	    // without destroying whatever's currently held first - every other
	    // caller only ever runs once on a fresh room load, so there's never
	    // anything to clean up first, but LOAD STATE can run repeatedly in
	    // the SAME room. Without this, the old held item instance gets
	    // orphaned (left behind, still following/overlapping the player)
	    // every time instead of being replaced, stacking up duplicates
	    if (instance_exists(holdItem)) instance_destroy(holdItem);
	    scrHoldItem(global.ssHoldItemType);
	}
}
