x += xVel;
y += yVel;

if (collision_rectangle(x-8, y-8, x+8, y+8, oSolid, 0, 0) and
    not collision_rectangle(x-8, y-8, x+8, y+8, oOlmec, 0, 0))
{
    x -= xVel;
    y -= yVel;
    if (global.hardMode)
    {
        // debug: HARD MODE - per request, yellow balls spawn an actual
        // boss instead of a regular enemy, matching Olmec's own fight
        // escalation (oOlmec/Step_0.gml's CREATE status already doubles
        // how many of these land per stomp in Hard Mode). Base pool is
        // scrRandomizerBossPool(false) - non-Olmec, see its own comment -
        // since this landing spot is a typical small-enemy slot, not the
        // roomy kind that script reserves Olmec himself for. oJaws (the
        // rushing water big fish)/oUFO/oMagmaMan/oSmashTrap (the moving
        // crush trap) added per a follow-up request even though they're
        // not "boss" objects by the Randomizer's own definition - they're
        // from the general enemy pool (or, for oSmashTrap, not an enemy
        // at all - just a solid hazard, like Olmec/oMovingSolid's own
        // parent chain, so same deal landing it in a tight spot), just
        // scarier/bigger-feeling picks fitting this escalation.
        // oOlmec ALSO added per that same request, despite his 62x64
        // collision box being exactly the "needs a roomy spot" case that
        // pool's own comment warns about for a typical small-enemy slot
        // like this one - if he's seen clipping into terrain here, that's
        // why, and the fix would be spawning him only when there's room.
        // Per a further follow-up request, his own odds are lowered
        // separately instead of just being one more equal-odds entry -
        // rolled rarely (1 in 100, lowered again from 1 in 50, itself
        // lowered from an initial 1 in 10, each per its own follow-up
        // request) on top of the normal pool pick, which only ever lands
        // on one of the rest
        var _bosses = array_concat(scrRandomizerBossPool(false), [oJaws, oUFO, oMagmaMan, oSmashTrap]);
        var _pick = _bosses[irandom(array_length(_bosses) - 1)];
        if (rand(1,100) == 1) _pick = oOlmec;
        if (_pick == oOlmec)
        {
            // debug: per request, fixing "camera moves to new olmec and
            // he's pre animation" - a plain instance_create(oOlmec) here
            // is indistinguishable, from oOlmec/Create_0.gml's own
            // perspective, from the room's real boss placement, so it was
            // running the FULL camera-lock/pre-awake-intro sequence (and
            // cascading into spawning 2 more clones of itself) for every
            // single minion Olmec a yellow ball happened to spawn. This
            // flag tells Create_0.gml to treat it as a plain extra enemy
            // instead, same as the Randomizer's own IDLE-skip
            global.spawningMinionOlmec = true;
            instance_create(x-8, y-8, _pick);
            global.spawningMinionOlmec = false;
        }
        else
        {
            instance_create(x-8, y-8, _pick);
        }
    }
    else if (global.modRandomizer)
    {
        // debug: RANDOMIZER - per request, yellow balls here spawn from the
        // same general pool as the rest of the mod's enemy swaps (every
        // real enemy, bosses included - scrRandomizerEnemyPool(), see its
        // own comment), plus oOlmec added in on top (that pool excludes him
        // for the general swap-sweep's own collision-box reasons, but this
        // is a separate ask: "any enemy including bosses and olmec" here
        // specifically). Flat equal odds across all of it, unlike HARD
        // MODE's separately-lowered Olmec roll above - this branch only
        // runs when HARD MODE is off (that one takes priority when both
        // are on, per request)
        var _pool = array_concat(scrRandomizerEnemyPool(), [oOlmec]);
        var _pick = _pool[irandom(array_length(_pool) - 1)];
        if (_pick == oOlmec)
        {
            // debug: same camera-hijack concern as HARD MODE's own Olmec
            // pick above - see that comment. global.modRandomizer alone
            // already makes oOlmec/Create_0.gml skip the intro/camera-lock
            // (and HARD MODE's clone-cascade can't fire while it's off),
            // but set this too for clarity/consistency with that other spot
            global.spawningMinionOlmec = true;
            instance_create(x-8, y-8, _pick);
            global.spawningMinionOlmec = false;
        }
        else
        {
            instance_create(x-8, y-8, _pick);
        }
    }
    else
    {
        if (rand(1,2) == 1) n = rand(1,4);
        else n = rand(1,5);
        switch (n)
        {
            case 1: { instance_create(x-8, y-8, oBat); break; }
            case 2: { instance_create(x-8, y-8, oSpider); break; }
            case 3: { instance_create(x-8, y-8, oSnake); break; }
            case 4: { instance_create(x-8, y-8, oFrog); break; }
            case 5: { instance_create(x-8, y-8, oFireFrog); break; }
        }
    }
    instance_destroy();
}

if (yVel < 6) yVel += 0.15;

/*if (collision_point(x, y, oDark, 0, 0) or
    collision_point(x, y, oDarkFall, 0, 0) or
    collision_point(x, y, oIce, 0, 0))
{
    instance_destroy();
}*/
/* */
/*  */
