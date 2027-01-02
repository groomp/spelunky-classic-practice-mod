function scrLoadState() {
	// LOAD STATE - restores the scrSaveState() checkpoint: player stats/
	// position, every tracked enemy/item/treasure/pushable block/door/trap/
	// boulder, and any destroyed terrain. Only enabled in the same room it
	// was saved in (see
	// scrSaveState's own comment) - loading into a different room could
	// land the saved x/y inside solid ground or outside that room's own
	// procedurally-generated layout, and the snapshotted instances
	// wouldn't belong to it either. Shared by oDebugItemMenu's LOAD STATE
	// row click and the global F9 hotkey (oScreen/Step_2.gml)
	if (not instance_exists(oPlayer1)) return;

	if (not global.ssValid)
	{
	    global.ssConfirmText = "NO STATE SAVED!";
	    global.ssConfirmColor = c_red;
	    global.ssConfirmTimer = 100;
	    return;
	}
	if (not instance_exists(oLevel) or global.ssGenerationId != global.ssSavedGenerationId or global.currLevel != global.ssCurrLevel)
	{
	    // debug: not in the saved level's own GENERATION right now (see
	    // scrInit's own comment on global.ssGenerationId - re-warping into
	    // the same level number still counts as "not it", since that's a
	    // fresh regeneration with a different seed/layout, not the
	    // original one) - regenerate it from its own seed and finish the
	    // restore once it's done loading, instead of just refusing (see
	    // scrLoadStateCrossLevel's own comment)
	    scrLoadStateCrossLevel();
	    return;
	}

	global.plife = global.ssPlife;
	global.bombs = global.ssBombs;
	global.rope = global.ssRope;
	global.money = global.ssMoney;
	global.kills = global.ssKills;

	// debug: per request, restore the music to where it was at save time.
	// Stops whatever's currently playing and restarts the saved track at
	// the saved position rather than just seeking in place - this also
	// covers scrLoadStateCrossLevel()'s call path, where oGame/Create_0.gml
	// already started THIS level's own natural track (at position 0) via
	// scrInitLevel() before reaching this same-room restore, same as it
	// does for every other level load
	if (global.music and global.ssMusicAsset != -1)
	{
	    stopAllMusic();
	    global.currentMusicInstance = SS_LoopMusic(global.ssMusicAsset);
	    global.currentMusicAsset = global.ssMusicAsset;
	    audio_sound_set_track_position(global.currentMusicInstance, global.ssMusicPosition);
	    scrApplyMusicPitch();
	}

	// debug: put back any terrain destroyed (bomb, mattock) since this
	// checkpoint was saved (see scrTrackDestroyedTerrain(), called from
	// oExplosion/Collision_oSolid.gml and oMattockHit/Other_7.gml, for where
	// global.ssDestroyedTerrain gets appended to). Checked against what's
	// CURRENTLY there first so loading the same checkpoint twice in a row
	// without re-saving doesn't stack duplicate instances on top of tiles
	// already restored by an earlier load
	for (var i = 0; i < array_length(global.ssDestroyedTerrain); i++)
	{
	    var _t = global.ssDestroyedTerrain[i];
	    if (not collision_point(_t.x, _t.y, oSolid, 0, 0))
	    {
	        var _new = instance_create(_t.x, _t.y, _t.obj);
	        _new.sprite_index = _t.spr;
	        _new.image_index = _t.img;
	    }
	}

	// debug: "actually go back in time" - tear down every enemy/item/
	// treasure/pushable block that exists NOW (clears out anything killed,
	// spawned, grabbed, or moved since the save), then recreate exactly
	// what scrSaveState() snapshotted via scrSaveStateCaptureInstance(). The
	// player's own held item is handled separately below (scrHoldItem()),
	// not part of this sweep - see scrSaveState()'s own comment
	//
	// instance_destroy(id, false) - the `false` skips running the Destroy
	// event. A plain instance_destroy() crashed here: oBomb's own Destroy
	// event does `enemyID.bombID = 0`, a dot-reference to an enemy that
	// this SAME sweep may have already destroyed a moment earlier ("Unable
	// to find any instance for object index ..."), and oPushBlock's Destroy
	// event spawns rubble/gold debris that has no business appearing out of
	// nowhere during a load. None of that per-instance cleanup logic is
	// meaningful here anyway - everything in these families is about to be
	// replaced wholesale by the loop below
	with (oEnemy) instance_destroy(id, false);
	with (oItem)
	{
	    if (id != oPlayer1.holdItem) instance_destroy(id, false);
	}
	with (oTreasure) instance_destroy(id, false);
	with (oMoveableSolid) instance_destroy(id, false);
	// debug: oMovingSolid (doors/smash+ceiling traps/boulders/dark falls/
	// thwomp traps) - same treatment, Olmec excluded (see scrSaveState's
	// own comment - he's restored in place further down instead)
	with (oMovingSolid)
	{
	    if (object_index != oOlmec) instance_destroy(id, false);
	}

	for (var i = 0; i < array_length(global.ssInstances); i++)
	{
	    var _s = global.ssInstances[i];
	    var _new = instance_create(_s.x, _s.y, _s.obj);
	    scrSaveStateApplyInstance(_new, _s);
	}

	// debug: Olmec restored IN PLACE on whatever oOlmec instance(s) still
	// exist, matched to the saved snapshot by position/creation order - NOT
	// destroyed and recreated like the families above (see scrSaveState's
	// own comment on why: recreating would re-run his Create event, which
	// spawns 2 more clones on HARD MODE). instance_find(oOlmec, i) walks
	// the currently-alive Olmec instances in the same stable order they
	// were captured in - if the count doesn't match (shouldn't happen
	// outside this feature's scope, e.g. if Olmec was somehow killed),
	// whatever doesn't line up is just left alone
	var _olmecCount = min(instance_number(oOlmec), array_length(global.ssOlmec));
	for (var i = 0; i < _olmecCount; i++)
	{
	    scrSaveStateApplyInstance(instance_find(oOlmec, i), global.ssOlmec[i]);
	}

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

	    // debug: regenerating a saved level elsewhere (scrLoadStateCrossLevel())
	    // doesn't guarantee pixel-perfect terrain fidelity with the
	    // original - this project's procedural generation turned out to
	    // depend on more hidden run-state than could be fully pinned down,
	    // so a restored position can occasionally land inside terrain that
	    // isn't quite identical anymore. If that happens, the game's own
	    // "crushed" check (further down in this same Step event) would
	    // kill the player outright on the very next frame - nudge outward
	    // to the nearest open spot first instead of letting that happen.
	    // Not needed for a same-room load (that terrain was never touched)
	    if (collision_point(x, y, oSolid, 0, 0))
	    {
	        var _found = false;
	        var _ox = x;
	        var _oy = y;
	        for (var _r = 4; _r <= 64 and not _found; _r += 4)
	        {
	            for (var _a = 0; _a < 360 and not _found; _a += 30)
	            {
	                var _tx = _ox + lengthdir_x(_r, _a);
	                var _ty = _oy + lengthdir_y(_r, _a);
	                if (not collision_point(_tx, _ty, oSolid, 0, 0))
	                {
	                    x = _tx;
	                    y = _ty;
	                    _found = true;
	                }
	            }
	        }
	        if (not _found and instance_exists(oEntrance))
	        {
	            x = oEntrance.x + 8;
	            y = oEntrance.y + 8;
	        }
	    }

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
