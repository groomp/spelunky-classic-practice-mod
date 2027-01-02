action_inherited();
cleanDeath = false;
if (global.cityOfGold) sprite_index = sGoldBlock; // never randomized - a meaningful level-type indicator, not a treasure tell
// debug: RANDOMIZER mod (global.modRandomizer) - plain-only, see
// oBrick/Create_0.gml's own comment on the pattern
else if (global.modRandomizer) sprite_index = scrRandomizerWallSprite("plain");
