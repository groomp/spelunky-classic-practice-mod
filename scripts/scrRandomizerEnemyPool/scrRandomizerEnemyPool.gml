function scrRandomizerEnemyPool() {
    // debug: RANDOMIZER mod - every real, placeable enemy/NPC under oEnemy
    // (confirmed via each one's own Create event: action_inherited() into
    // oEnemy's shared baseline, plus its own hp/AI state), used by
    // scrInitLevel()'s post-generation swap sweep as the GENERAL pool -
    // i.e. what a normal, non-boss, non-Hawkman enemy slot can become.
    // Bosses included per request (max chaos accepted). oShopkeeper
    // explicitly EXCLUDED per request (a legitimately placed one is
    // load-bearing for his own shop - see scrInitLevel.gml's own comment
    // on why he's also skipped as a swap-OUT target, not just missing
    // here as a swap-IN result).
    //
    // oOlmec deliberately EXCLUDED from this general pool - per request
    // ("olmec is buggy" / "make olmec spawns be only boss characters"):
    // his collision box (62x64) is much bigger than a typical small
    // enemy's spot, so swapping him into an arbitrary oEnemy slot could
    // leave him clipped partway into terrain that was only ever validated
    // for the original tiny enemy's size. scrInitLevel.gml's own sweep now
    // only offers oOlmec as a result for slots that were ALREADY a boss
    // (oYetiKing/oAlienBoss/oTombLord) - those spawn spots are roomy
    // enough for him. (His camera-locking intro and pre-awake sprite are
    // both already handled in his own Create_0.gml when global.
    // modRandomizer is on - not this script's concern.)
    //
    // oHawkman also EXCLUDED as a SWAP-IN result here - per request,
    // wherever a Hawkman was originally placed, scrInitLevel.gml's sweep
    // forces that slot to become a random boss (non-Olmec) instead of
    // drawing from this pool. He can still turn up as what some OTHER
    // (non-Hawkman, non-boss) slot becomes, via scrRandomizerBossPool()
    // below being unioned into the general case - see scrInitLevel.gml's
    // own comment for the exact rules.
    //
    // Deliberately EXCLUDES the other members of the oEnemy family that
    // exist for collision/effect/trap reasons, not as placeable creatures
    // (confirmed via their own Create events - no action_inherited(), no
    // hp, just a timer/velocity/trap state): oExplosion, oBullet, oLaser,
    // oPsychicWave, oPsychicWaveP, oWeb, oWebBall, oFly, oArrowTrapTest,
    // oSpringTrap, oUFOCrash. Swapping one of those into a creature (or a
    // creature into one of those) would just look broken, not fun.
    //
    // debug: this used to weight entries by area (foreign-to-the-current-
    // level enemies 6x more likely than native ones) - per request,
    // dropped that entirely in favor of combining every area's enemies
    // into one pool with flat, equal odds for all of them, regardless of
    // which area is currently generating
    return [
        oSnake, oBat, oCaveman,
        oSpider, oSpiderHang, oGiantSpider, oGiantSpiderHang,
        oManTrap, oFireFrog, oFrog, oMonkey,
        oPiranha, oDeadFish, oZombie, oVampire, oJaws,
        oUFO, oYeti, oYetiKing, oAlien, oAlienBoss,
        oHawkman, oTombLord,
        oScarab, oSkeleton, oMagma, oMagmaMan,
    ];
}
