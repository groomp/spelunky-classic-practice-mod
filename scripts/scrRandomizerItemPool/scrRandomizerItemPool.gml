function scrRandomizerItemPool(_equipmentOnly = false) {
    // debug: RANDOMIZER mod - every real, standalone pickup usable as a
    // scattered level item (scrInitLevel()'s post-generation sweep).
    // Equipment/consumables, each confirmed via its own Create event to be
    // a real, independently spawnable collectible (type/value/canCollect
    // set there, not just a visual effect or a "Tile" wall-embedded
    // precursor), plus a curated set of loose treasure pickups.
    //
    // Deliberately EXCLUDES keys and the Damsel per request - keys are
    // tied 1-to-1 with their own door/vault, and the Damsel is an NPC with
    // her own rescue/carry logic, not a loose pickup. Also excludes oGold,
    // oGoldBig, oXGold (no Create event at all - not confirmed real
    // pickups, likely score-popup/visual-only) and every "*Tile" treasure
    // variant (the wall-embedded precursor, not the loose pickup itself).
    //
    // _equipmentOnly=true returns just the equipment/consumables, no
    // treasure - used for the Idol replacement specifically (per request,
    // gems/gold aren't the same kind of thing as an Idol, which is itself
    // an item, not a currency pickup)
    var _equipment = [
        oPaste, oBombBox, oBombBag, oWebCannon, oShotgun, oPistol,
        oMachete, oBow, oRopePile, oSpringShoes, oSpectacles, oGloves,
        oMitt, oCapePickup, oSpikeShoes, oCompass, oMattock, oJetpack,
        oTeleporter, oParaPickup,
    ];
    if (_equipmentOnly) return _equipment;
    return array_concat(_equipment, [
        oGoldBar, oGoldBars, oGoldNugget, oGoldChunk, oRuby, oRubyBig,
        oEmerald, oEmeraldBig, oSapphire, oSapphireBig,
    ]);
}
