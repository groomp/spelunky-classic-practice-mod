action_inherited();
image_speed = 0.5;
setCollisionBounds(4, 4, 12, 12);
origX = 0;
origY = 0;
xVel = 0;
yVel = 0;
xAcc = 0.2;
yAcc = 0.2;
counter = rand(10,30);
if (global.levelType == 0) value = 4000;
else if (global.levelType == 1) value = 8000;
else if (global.levelType == 3) value = 12000;
// debug: vanilla Scarabs only ever spawn in Mines/Jungle/Temple (levelType
// 0/1/3), so this chain never needed to cover Ice Caves (2) or Olmec's
// level (4) - left `value` unset there, crashing Collision_oCharacter's
// "global.collect += value;" the first time it read it. RANDOMIZER's
// enemy-type swap (scrRandomizerEnemyPool/oEnemy/Step_0.gml) can place a
// Scarab in any level type though, which is what actually hit this -
// falling back to Temple's own value covers every level type instead of
// just the 3 vanilla ever needed
else value = 12000;

// stats
hp = 1;
invincible = 0;
bloodless = true;

// status
IDLE = 0;
ATTACK = 1;

status = IDLE;

shakeCounter = 0;
shakeToggle = 1;
