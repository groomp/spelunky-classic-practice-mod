action_inherited();
n = rand(1,10);

if (n == 1) sprite_index = sBrick2;

n = rand(1,100);
if (n < 20) sprite_index = sBrickGold;
else if (n < 30) sprite_index = sBrickGoldBig;
else if (isLevel() and x > 1 and x < room_width-16 and y > 1 and y < room_height-16)
{
    if (rand(1,100) == 1) instance_create(x+8, y+8, oSapphireBig);
    else if (rand(1,120) == 1) instance_create(x+8, y+8, oEmeraldBig);
    else if (rand(1,140) == 1) instance_create(x+8, y+8, oRubyBig);
    else if (rand(1,1200) == 1) scrGenerateItem(x+8, y+8, 2);
}

// debug: RANDOMIZER mod (global.modRandomizer) - cosmetic only, after the
// gold-tell roll just above has already happened normally. Re-skins
// within the SAME visual category the roll just landed on (plain/gold/
// gold-big - see scrRandomizerWallSprite's own comment), so a gold
// sprite still reliably means "there's a gem/item here" after reskinning,
// just using a randomly-chosen world's own version of that tell
if (global.modRandomizer)
{
    if (sprite_index == sBrickGoldBig) sprite_index = scrRandomizerWallSprite("goldBig");
    else if (sprite_index == sBrickGold) sprite_index = scrRandomizerWallSprite("goldSmall");
    else sprite_index = scrRandomizerWallSprite("plain");
}

