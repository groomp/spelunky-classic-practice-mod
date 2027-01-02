function scrInitLevel() {
	//
	// scrInitLevel()
	//
	// Calls scrLevelGen(), scrRoomGen*(), and scrEntityGen() to build level.
	//

	/**********************************************************************************
	    Copyright (c) 2008, 2009 Derek Yu and Mossmouth, LLC
    
	    This file is part of Spelunky.

	    You can redistribute and/or modify Spelunky, including its source code, under
	    the terms of the Spelunky User License.

	    Spelunky is distributed in the hope that it will be entertaining and useful,
	    but WITHOUT WARRANTY.  Please see the Spelunky User License for more details.

	    The Spelunky User License should be available in "Game Information", which
	    can be found in the Resource Explorer, or as an external file called COPYING.
	    If not, please obtain a new copy of Spelunky from <http://spelunkyworld.com/>
    
	***********************************************************************************/

	// debug: SEED - force-reapply the locked seed so this level regenerates
	// deterministically (for repeated practice, or after typing in a
	// specific seed number); otherwise just capture whatever seed is about
	// to produce this level, for display/locking later.
	//
	// debug: offset by global.currLevel, not just the raw locked seed on its
	// own - re-seeding to the EXACT same value for every level meant 1-2,
	// 1-3, 1-4 etc. all replayed the identical RNG sequence from scratch,
	// producing (near) identical layouts instead of a complete run's worth
	// of distinct levels (confirmed - this is what made a "seeded run" look
	// like the same level repeated). Still reproduces one single level
	// identically on retry (practice-locking a level you haven't left
	// yet keeps global.currLevel unchanged, so the resulting seed is the
	// same each time) - this fixes the whole-run case without breaking the
	// single-level one
	if (global.debugSeedLocked) random_set_seed(global.debugSeed + global.currLevel);
	else global.debugSeed = random_get_seed();

	// debug: fingerprints THIS specific generation, see scrInit's own
	// comment on global.ssGenerationId for why this exists instead of just
	// relying on oLevel's own instance id (reused ids caused re-warping
	// into the same level number to be mistaken for "already there, no
	// regeneration needed" by LOAD STATE's same-level check)
	global.ssGenerationId += 1;

	// debug: LOAD STATE's cross-level warp (scrLoadStateCrossLevel()) needs
	// the EXACT value random_set_seed() just got primed to for THIS level,
	// not global.debugSeed on its own - in the locked branch above,
	// debugSeed is a base value with +currLevel added only at the call
	// site, never written back, so capturing debugSeed alone loses that
	// offset and reproducing it blind (always assuming "locked") silently
	// reseeds to the wrong value for a level that was actually generated
	// unlocked - a terrain/entity layout mismatch that's otherwise
	// invisible until something restored to its old coordinates finds no
	// solid ground there anymore. This is the one number that reproduces
	// this exact level's generation regardless of which branch just ran
	global.ssLevelEffectiveSeed = global.debugSeedLocked ? (global.debugSeed + global.currLevel) : global.debugSeed;

	global.levelType = 0;
	//global.currLevel = 16;
	if (global.currLevel > 4 and global.currLevel < 9) global.levelType = 1;
	if (global.currLevel > 8 and global.currLevel < 13) global.levelType = 2;
	if (global.currLevel > 12 and global.currLevel < 16) global.levelType = 3;
	if (global.currLevel == 16) global.levelType = 4;

	if (global.currLevel <= 1 or
	    global.currLevel == 5 or
	    global.currLevel == 9 or
	    global.currLevel == 13)
	{
	    global.hadDarkLevel = false;
	}

	// global.levelType = 3; // debug

	// DEBUG MODE //
	/*
	if (global.currLevel == 2) global.levelType = 4;
	if (global.currLevel == 3) global.levelType = 2;
	if (global.currLevel == 4) global.levelType = 3;
	if (global.currLevel == 5) global.levelType = 4;
	*/

	// global.levelType = 0;

	global.startRoomX = 0;
	global.startRoomY = 0;
	global.endRoomX = 0;
	global.endRoomY = 0;
	oGame.levelGen = false;

	// this is used to determine the path to the exit (generally no bombs required)
	for (i = 0; i < 4; i += 1)
	{
	    for (j = 0; j < 4; j += 1)
	    {
	        global.roomPath[i,j] = 0;
	    }
	}

	// side walls
	if (global.levelType == 4)
	    k = 54;
	else if (global.levelType == 2)
	    k = 38;
	else if (global.lake)
	    k = 41;
	else
	    k = 33;
	for (i = 0; i <= 42; i += 1)
	{
	    for (j = 0; j <= k; j += 1)
	    {
	        if (not isLevel())
	        {
	            i = 999;
	            j = 999;
	        }
	        else if (global.levelType == 2)
	        {
	            if (i*16 == 0 or
	                i*16 == 656 or
	                j*16 == 0)
	            {
	                obj = instance_create(i*16, j*16, oDark);
	                obj.invincible = true;
	                obj.sprite_index = sDark;
	            }
	        }
	        else if (global.levelType == 4)
	        {
	            if (i*16 == 0 or
	                i*16 == 656 or
	                j*16 == 0)
	            {
	                obj = instance_create(i*16, j*16, oTemple);
	                obj.invincible = true;
	                if (not global.cityOfGold) obj.sprite_index = sTemple;
	            }
	        }
	        else if (global.lake)
	        {
	            if (i*16 == 0 or
	                i*16 == 656 or
	                j*16 == 0 or
	                j*16 >= 656)
	            {
	                obj = instance_create(i*16, j*16, oLush); obj.sprite_index = sLush;
	                obj.invincible = true;
	            }
	        }
	        else if (i*16 == 0 or
	            i*16 == 656 or
	            j*16 == 0 or
	            j*16 >= 528)
	        {
	            if (global.levelType == 0) { obj = instance_create(i*16, j*16, oBrick); obj.sprite_index = sBrick; }
	            else if (global.levelType == 1) { obj = instance_create(i*16, j*16, oLush); obj.sprite_index = sLush; }
	            else { obj = instance_create(i*16, j*16, oTemple); if (not global.cityOfGold) obj.sprite_index = sTemple; }
	            obj.invincible = true;
	        }
	    }
	}

	if (global.levelType == 2)
	{
	    for (i = 0; i <= 42; i += 1)
	    {
	        instance_create(i*16, 40*16, oDark);
	        //instance_create(i*16, 35*16, oSpikes);
	    }
	}

	if (global.levelType == 3)
	{
	    __background_set( e__BG.Index, 0, bgTemple );
	}

	global.temp1 = global.gameStart;
	scrLevelGen();

	global.cemetary = false;
	// debug: RANDOMIZER mod - same area-decoupling as the other level
	// feelings in scrLevelGen.gml (global.modFeelingArea, set there right
	// before this runs) - equals global.levelType when Randomizer is off
	if (global.modFeelingArea == 1 and rand(1,global.probCemetary) == 1) global.cemetary = true;

	// NOTE: iterating "with (oRoom) { ... }" (or re-querying instance_find mid-loop and
	// using "with" on each result) unreliably stops dispatching after a handful of
	// instances in some rooms (observed: rOlmec) despite instance_number()/instance_find()
	// correctly reporting and reading all of them. Root cause not identified; worked around
	// by snapshotting every marker's position up front, then driving generation directly in
	// oGame's own context (x/y temporarily overridden) instead of "with"-ing each marker.
	var __roomCount = instance_number(oRoom);
	var __roomXs = array_create(__roomCount);
	var __roomYs = array_create(__roomCount);
	for (var __i = 0; __i < __roomCount; __i += 1)
	{
	    var __inst = instance_find(oRoom, __i);
	    __roomXs[__i] = __inst.x;
	    __roomYs[__i] = __inst.y;
	}

	var __savedX = x;
	var __savedY = y;
	for (var __i = 0; __i < __roomCount; __i += 1)
	{
	    x = __roomXs[__i];
	    y = __roomYs[__i];
	    if (global.modRandomizer and global.snakePit)
	    {
	        // debug: RANDOMIZER mod - a level feeling's own structural
	        // content only renders through its "home" generator (see the
	        // big comment on the mixed-generation branch below) - now that
	        // global.modFeelingArea (scrLevelGen.gml) lets a feeling roll
	        // for a DIFFERENT area than this level's real global.levelType,
	        // the WHOLE level has to be built by the feeling's own home
	        // generator regardless of levelType, not the mixed-per-room
	        // roll and not the real-levelType vanilla dispatch below
	        scrRoomGen();
	    }
	    else if (global.modRandomizer and global.cemetary)
	    {
	        scrRoomGen2();
	    }
	    else if (global.modRandomizer and (global.alienCraft or global.yetiLair))
	    {
	        if (global.yetiLair) scrRoomGenYeti();
	        else scrRoomGen3();
	    }
	    else if (global.modRandomizer and global.sacrificePit)
	    {
	        scrRoomGen4();
	    }
	    else if (global.modRandomizer and global.levelType >= 0 and global.levelType <= 3
	        and not global.blackMarket and not global.lake and not global.cityOfGold)
	    {
	        // debug: RANDOMIZER mod - mix room TEMPLATES/LAYOUTS themselves,
	        // not just cosmetic wall sprites (see each wall object's own
	        // Create event, and scrSetupWalls.gml's RANDOMIZER guards, for
	        // that separate cosmetic piece). Each room marker in the level
	        // independently rolls which of the 4 areas' own generator
	        // builds it, so a single level can genuinely combine Mines/
	        // Jungle/Ice Caves/Temple room shapes, not just their colors.
	        // Confirmed safe to call any of these regardless of the level's
	        // own global.levelType: none of scrRoomGen/scrRoomGen2/
	        // scrRoomGen3/scrRoomGen4 read global.levelType internally -
	        // each is fully self-contained, keyed only off x/y (this room
	        // marker's position, set above) and the level-wide, generator-
	        // agnostic global.roomPath connectivity grid every one of them
	        // already reads the same way to place its own doors, so the
	        // level stays just as traversable mixed as it would unmixed.
	        //
	        // Only reached when NO level feeling is active - every one of
	        // them (handled in the branches above) needs its own home
	        // generator building the WHOLE level instead: scrLevelGen()
	        // marks the room(s) that should hold e.g. the Alien Craft or
	        // Sacrifice Pit with special global.roomPath codes (6-9), and
	        // only that feeling's own home generator (scrRoomGen3 for
	        // Alien Craft, scrRoomGen4 for Sacrifice Pit, scrRoomGen for
	        // Snake Pit, scrRoomGen2 for Cemetery) knows how to turn those
	        // codes into the right room - handing that marker to a
	        // different area's generator at random would silently drop the
	        // feeling's content entirely instead of placing it. Black
	        // Market/Lake/City of Gold are excluded here for the same
	        // reason (each has its own fixed dispatch elsewhere)
	        switch (rand(0, 3))
	        {
	            case 0: scrRoomGen(); break;
	            case 1: scrRoomGen2(); break;
	            case 2: scrRoomGen3(); break;
	            case 3: scrRoomGen4(); break;
	        }
	    }
	    else if (global.levelType == 0) scrRoomGen();
	    else if (global.levelType == 1)
	    {
	        if (global.blackMarket) scrRoomGenMarket();
	        else scrRoomGen2();
	    }
	    else if (global.levelType == 2)
	    {
	        if (global.yetiLair) scrRoomGenYeti();
	        else scrRoomGen3();
	    }
	    else if (global.levelType == 3) scrRoomGen4();
	    else scrRoomGen5();
	}
	x = __savedX;
	y = __savedY;

	// debug: RANDOMIZER - per request, add 20 random enemies to Olmec's
	// level to begin. Olmec's room is hand-built with no oRoom markers in
	// it, so the whole marker-dispatch loop above runs zero times for it
	// (__roomCount is 0) - nothing else would ever populate this level
	// with anything when Randomizer is on, unlike every other level type
	// which gets its usual generated population regardless. Scattered
	// across the room's playable interior (672x880, per rOlmec's own
	// roomSettings - staying a couple tiles clear of the outer wall ring
	// built above). Plain scrRandomizerEnemyPool() here, not oOlmec added
	// in like the yellow-ball spawn pool - spawning 20 extra full Olmecs
	// was never the ask, just 20 ordinary enemies
	if (global.modRandomizer and global.levelType == 4)
	{
		// debug: per request, fixing "enemies can kill you in the intro
		// cutscene" - oPlayer1.active stays false (helpless, no input)
		// through the whole real camera-lock/wake-up sequence, same as any
		// normal Olmec fight, but active=false only blocks the PLAYER's own
		// control (see oOlmec/Collision_oCharacter... er, oEnemy/
		// Collision_oCharacter.gml - damage only ever checks
		// other.invincible, never other.active) - it does nothing to stop
		// one of these 20 from just walking up and hitting a player who
		// can't yet move or fight back. rOlmec places oPlayer1 at one of 2
		// fixed entrances (16,544)/(640,544) depending which side the level
		// was entered from - keep a clear radius around BOTH, since either
		// could be the real one this visit
		var _pool = scrRandomizerEnemyPool();
		repeat (20)
		{
			var _enemy = _pool[irandom(array_length(_pool) - 1)];
			var _ex = 0;
			var _ey = 0;
			var _tries = 0;
			do
			{
				_ex = irandom_range(32, 624);
				_ey = irandom_range(32, 832);
				_tries += 1;
			}
			until ((point_distance(_ex, _ey, 16, 544) > 96 and point_distance(_ex, _ey, 640, 544) > 96) or _tries > 20);
			var _newEnemy = instance_create(_ex, _ey, _enemy);
			// debug: per request, fixing "enemies ... shooting bullets that
			// will kill the player as soon as the animation finished" - the
			// entrance-distance check above only protects against MELEE
			// range at spawn time, not a ranged attacker (oAlien/oUFO/etc)
			// that can still shoot across the whole room during the real
			// intro/wake-up sequence oPlayer1 is helpless through (see the
			// comment above - active=false blocks control, not damage).
			// instance_deactivate_object() on a specific instance id fully
			// suspends ALL of its events (Step included) - actually freezes
			// it in place, not just "can't see the player yet" - reactivated
			// by oOlmec/Step_0.gml once the real fight's intro actually
			// finishes (global.randomizerFrozenEnemies, declared in
			// scrInit.gml)
			instance_deactivate_object(_newEnemy);
			array_push(global.randomizerFrozenEnemies, _newEnemy);
		}
	}

	global.darkLevel = false;
	//if (not global.hadDarkLevel and global.currLevel != 0 and global.levelType != 2 and global.currLevel != 16 and rand(1,1) == 1)
	if (not global.hadDarkLevel and not global.noDarkLevel and global.currLevel != 0 and global.currLevel != 1 and global.levelType != 2 and global.currLevel != 16 and rand(1,global.probDarkLevel) == 1)
	{
	    global.darkLevel = true;
	    global.hadDarkLevel = true;
	    //instance_create(oPlayer1.x, oPlayer1.y, oFlare);
	}

	if (global.blackMarket) global.darkLevel = false;

	global.genUdjatEye = false;
	if (not global.madeUdjatEye)
	{
	    if (global.currLevel == 2 and rand(1,3) == 1) global.genUdjatEye = true;
	    else if (global.currLevel == 3 and rand(1,2) == 1) global.genUdjatEye = true;
	    else if (global.currLevel == 4) global.genUdjatEye = true;
	}

	global.genMarketEntrance = false;
	if (not global.madeMarketEntrance)
	{
	    if (global.currLevel == 5 and rand(1,3) == 1) global.genMarketEntrance = true;
	    else if (global.currLevel == 6 and rand(1,2) == 1) global.genMarketEntrance = true;
	    else if (global.currLevel == 7) global.genMarketEntrance = true;
	}

	////////////////////////////
	// ENTITY / TREASURES
	////////////////////////////
	global.temp2 = global.gameStart;
	if (not isRoom("rTutorial") and not isRoom("rLoadLevel")) scrEntityGen();

	// debug: RANDOMIZER mod (global.modRandomizer, oDebugItemMenu's
	// modRowRandomizer) - swap every enemy scrEntityGen() (and the
	// scrRoomGen*() room templates before it) just placed into a random
	// real enemy type from scrRandomizerEnemyPool(). Deliberately done
	// here, as one standalone sweep right after generation finishes, NOT
	// inside oEnemy's own Create or Step event: every enemy object's own
	// Create AND Step both start with action_inherited(), chaining into
	// oEnemy's shared version of that same event first and then
	// continuing with that specific enemy's own type-specific code
	// (hp/sprite/AI fields, movement, death checks...) afterward, in the
	// SAME event call - putting the swap in either one would let the
	// ORIGINAL type's remaining event code keep running against the
	// now-different, already-swapped instance right after, stamping the
	// wrong type's fields onto it (or running its death check against the
	// new type's hp). A `with` sweep called from here, outside every
	// instance's own event chain entirely, has nothing left to run
	// afterward per-instance - just the swap itself - so that whole class
	// of bug doesn't apply
	if (global.modRandomizer and not isRoom("rTutorial") and not isRoom("rLoadLevel"))
	{
	    var _pool = scrRandomizerEnemyPool();
	    var _bossPool = scrRandomizerBossPool(false);        // non-Olmec bosses only
	    var _bossPoolWithOlmec = scrRandomizerBossPool(true); // + Olmec, for boss-sized spots
	    with (oEnemy)
	    {
	        // debug: oShopkeeper is oEnemy-family too, but a legitimately
	        // placed one is load-bearing for his own shop (payment
	        // enforcement, anger-on-theft) - swapping him away leaves the
	        // shop with no shopkeeper at all, making everything in it
	        // effectively free. scrRandomizerEnemyPool() already excludes
	        // oShopkeeper as a possible SWAP-IN result; skip him here too
	        // as a swap-OUT target, so shops keep working normally
	        if (object_index == oShopkeeper) continue;

	        // debug: RANDOMIZER - per request, Olmec can't be the result of
	        // this swap until the first 20 random spawns (every instance
	        // this loop considers, Olmec or not) have already happened this
	        // session - see global.randomizerSpawnCount's own declaration
	        // in scrInit.gml. Counted here, once per instance, regardless
	        // of which branch below ends up using it
	        global.randomizerSpawnCount += 1;

	        // debug: if this swap's target is oOlmec, his own Create event
	        // (re-run by instance_change below) already checks
	        // global.modRandomizer itself and skips his camera-locking
	        // intro entirely - see oOlmec/Create_0.gml's own comment. Also
	        // covers any Hard Mode clones he spawns from there, which never
	        // pass through this `with` loop at all
	        //
	        // debug: RANDOMIZER mod - two special cases per request:
	        // (1) a Hawkman slot always becomes a random boss, excluding
	        // Olmec - oHawkman's own spot is just a normal small-enemy
	        // spawn point, same clipping risk as any other non-boss slot;
	        // (2) a slot that was ALREADY a boss (oYetiKing/oAlienBoss/
	        // oTombLord) can become another boss OR Olmec specifically -
	        // those are the only spots roomy enough for him, which is also
	        // why the general pool (scrRandomizerEnemyPool()) excludes him
	        // entirely now ("olmec is buggy" - his 62x64 collision box
	        // clipping into terrain sized for a tiny enemy)
	        if (object_index == oHawkman)
	        {
	            instance_change(_bossPool[irandom(array_length(_bossPool) - 1)], true);
	        }
	        else if (object_index == oYetiKing or object_index == oAlienBoss or object_index == oTombLord)
	        {
	            var _thisBossPool = (global.randomizerSpawnCount > 20) ? _bossPoolWithOlmec : _bossPool;
	            instance_change(_thisBossPool[irandom(array_length(_thisBossPool) - 1)], true);
	        }
	        else
	        {
	            instance_change(_pool[irandom(array_length(_pool) - 1)], true);
	        }
	    }
	}

	// debug: RANDOMIZER mod (global.modRandomizer) - scatters extra random
	// items around the level and replaces every Idol with a random item.
	// Anchored on spots scrEntityGen() (and the scrRoomGen*() templates
	// before it) already proved safe to place something at - existing
	// treasure piles and the (already re-randomized, just above) enemy
	// spots - rather than re-deriving "is this an open floor tile" from
	// scratch. Modest 1-in-6 odds per anchor so this adds flavor without
	// flooding every level with items.
	if (global.modRandomizer and not isRoom("rTutorial") and not isRoom("rLoadLevel"))
	{
	    var _itemPool = scrRandomizerItemPool();
	    with (oTreasure)
	    {
	        // debug: RANDOMIZER mod - every equipment object's own Create
	        // event sets a hardcoded shop price (e.g. oJetpack's own
	        // Create_0.gml sets cost=20000) expecting whatever creates it
	        // in a real shop (scrShopItemsGen.gml) to leave that as the
	        // sale price - a scattered item created directly like this
	        // keeps that same cost, and the game's own "does this need to
	        // be paid for" check (scrStealItem()) goes by cost>0 alone, not
	        // forSale - so it got treated as a shop purchase (confirmed:
	        // that's why "free" scattered items weren't free in levels with
	        // shops). Zero it out explicitly, same as scrDebugGiveItem()
	        // already does for the debug menu's own item grants
	        if (irandom(5) == 0)
	        {
	            var _it = instance_create(x, y - 4, _itemPool[irandom(array_length(_itemPool) - 1)]);
	            _it.cost = 0;
	            _it.forSale = false;
	        }
	    }
	    with (oEnemy)
	    {
	        if (irandom(5) == 0)
	        {
	            var _it = instance_create(x, y - 4, _itemPool[irandom(array_length(_itemPool) - 1)]);
	            _it.cost = 0;
	            _it.forSale = false;
	        }
	    }
	    // debug: equipment/consumables only here, no gems/gold - per
	    // request, a currency pickup isn't the same kind of thing as an
	    // Idol (itself a carried item, not currency)
	    var _idolPool = scrRandomizerItemPool(true);
	    with (oGoldIdol)
	    {
	        instance_change(_idolPool[irandom(array_length(_idolPool) - 1)], true);
	        // debug: RANDOMIZER mod - same cost-stomping fix as the scatter
	        // sweep above, needed here too since instance_change() re-runs
	        // the new type's own Create event
	        cost = 0;
	        forSale = false;
	        // debug: RANDOMIZER mod - re-arm the idol's own trap-trigger flag,
	        // which the new type's Create event just reset back to oItem's
	        // baseline (false) - per request, picking up the replacement
	        // should still set off whatever trap the real Idol would have
	        // (oPlayer1/Step_0.gml's own pickup code now checks this flag
	        // instead of holdItem.type, specifically so this still works after
	        // the swap)
	        trigger = true;
	    }
	}

	if (instance_exists(oEntrance) and not global.customLevel)
	{
	    oPlayer1.x = oEntrance.x+8;
	    oPlayer1.y = oEntrance.y+8;
	}

	if (global.darkLevel or
	    global.blackMarket or
	    global.snakePit or
	    global.cemetary or
	    global.lake or
	    global.yetiLair or
	    global.alienCraft or
	    global.sacrificePit or
	    global.cityOfGold)
	{
	    if (not isRoom("rLoadLevel"))
	    {
	        with oPlayer1 { alarm[0] = 10; }
	    }
	}

	if (global.levelType == 4) scrSetupWalls(864);
	else if (global.lake) scrSetupWalls(656);
	else scrSetupWalls(528);

	// add background details
	if (global.graphicsHigh)
	{
	    repeat(20)
	    {
	        // bg = instance_create(16*rand(1,42), 16*rand(1,33), oCaveBG);
	        if (global.levelType == 1 and rand(1,3) < 3)
	            tile_add(bgExtrasLush, 32*rand(0,1), 0, 32, 32, 16*rand(1,42), 16*rand(1,33), 10002);
	        else if (global.levelType == 2 and rand(1,3) < 3)
	            tile_add(bgExtrasIce, 32*rand(0,1), 0, 32, 32, 16*rand(1,42), 16*rand(1,33), 10002);
	        else if (global.levelType == 3 and rand(1,3) < 3)
	            tile_add(bgExtrasTemple, 32*rand(0,1), 0, 32, 32, 16*rand(1,42), 16*rand(1,33), 10002);
	        else
	            tile_add(bgExtras, 32*rand(0,1), 0, 32, 32, 16*rand(1,42), 16*rand(1,33), 10002);
	    }
	}

	oGame.levelGen = true;

	// generate angry shopkeeper at exit if murderer or thief
	if (global.murderer or global.thiefLevel > 0)
	{
	    with oExit
	    {
	        if (type == "Exit")
	        {
	            obj = instance_create(x, y, oShopkeeper);
	            obj.status = 4;
	        }
	    }
	    // global.thiefLevel -= 1;
	}

	with oTreasure
	{
	    if (collision_point(x, y, oSolid, 0, 0))
	    {
	        obj = instance_place(x, y, oSolid);
	        if (obj.invincible) instance_destroy();
	    }
	}

	with oWater
	{
	    if (sprite_index == sWaterTop or sprite_index == sLavaTop)
	    {
	        scrCheckWaterTop();
	    }
	    /*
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
	    */
	}

	global.temp3 = global.gameStart;


}
