action_inherited();
if (rand(1,80) == 1) instance_create(x, y, oFrozenCaveman);
// else if (rand(1,800) == 1) scrGenerateItem(x+8, y+8, 2);

// debug: RANDOMIZER mod (global.modRandomizer) - unlike the other wall
// types, ice is deliberately NOT cosmetically reskinned at all. Its look
// is a functional promise (collision_point(..., oIce, ...) is what makes
// a tile slippery in oPlayer1/Step_0.gml, independent of sprite), so
// disguising it as a brick/lush/temple/dark/block tile would make a
// normal-looking tile secretly slippery - reported after playtesting. See
// scrRandomizerWallSprite's own comment for the other half of this fix
// (sIce removed from the "plain" pool the other wall types draw from).
