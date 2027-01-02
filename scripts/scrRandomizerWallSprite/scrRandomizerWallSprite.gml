function scrRandomizerWallSprite(_category) {
    // debug: RANDOMIZER mod (global.modRandomizer) - called from each
    // solid wall object's own Create event (oBrick/oLush/oTemple/oDark/
    // oIce/oBlock), AFTER its own sprite logic has already run, to
    // cosmetically re-skin it with a randomly-picked sprite from across
    // every world's own tileset. _category is whichever visual category
    // that existing logic's own roll landed on:
    //   "plain"     - an ordinary wall, no treasure underneath
    //   "goldSmall" - this wall's gold-tell sprite (visually flags a
    //                 small gem/item hidden here - oSapphireBig/
    //                 oEmeraldBig/oRubyBig/scrGenerateItem(,,2))
    //   "goldBig"   - same gold-tell, the bigger-looking variant
    // Picking within the SAME category (not just any sprite at random)
    // keeps that gold-tell meaningful after reskinning - a gold sprite
    // still reliably means "something's hidden here", just using a
    // random world's own version of the tell instead of necessarily
    // this wall's own world. oIce/oBlock have no gold-tell sprites of
    // their own (no treasure roll happens for them at all), so they only
    // ever call this with "plain" - never contribute to the goldSmall/
    // goldBig pools, since nothing ever needs to randomize INTO an ice/
    // block-flavored "this has treasure" look that doesn't exist.
    //
    // debug: sIce is deliberately NOT in the "plain" pool below - ice is
    // the one wall flavor where the look is a functional promise, not
    // just cosmetic (collision_point(..., oIce, ...) is what makes a tile
    // slippery in oPlayer1/Step_0.gml, regardless of its sprite). A
    // brick/lush/temple/dark/block tile rolling sIce here would look
    // slippery without being slippery; oIce itself no longer calls this
    // function at all (see its own Create_0.gml) so a real ice tile can't
    // roll a non-ice look and quietly become a surprise slippery patch of
    // normal-looking ground - both directions of the same reported bug.
    switch (_category)
    {
        case "goldBig":
            switch (rand(0, 3))
            {
                case 0: return sBrickGoldBig;
                case 1: return sLushGoldBig;
                case 2: return sTempleGoldBig;
                case 3: return sDarkGoldBig;
            }
        case "goldSmall":
            switch (rand(0, 3))
            {
                case 0: return sBrickGold;
                case 1: return sLushGold;
                case 2: return sTempleGold;
                case 3: return sDarkGold;
            }
        default: // "plain"
            switch (rand(0, 5))
            {
                case 0: return sBrick;
                case 1: return sBrick2;
                case 2: return sLush;
                case 3: return sTemple;
                case 4: return sDark;
                case 5: return sBlock;
            }
    }
}
