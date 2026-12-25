/// @description  Create Game
drawStatus = 0;
moneyCount = 0;
wasDead = false;
globalvar debug;
debug = false;
global.ghostExists = false;

damsel = false;
idol = false;
altar = false;

// Black Market
genClothingShop = false;
genBombShop = false;
genSupplyShop = false;
genRareShop = false;
genWeaponShop = false;

show_debug_message("room=" + room_get_name(room) + " oDebugItemMenu count=" + string(instance_number(oDebugItemMenu)) + " oScreen count=" + string(instance_number(oScreen)));
if (instance_number(oGame) > 1) instance_destroy();

moveableSolidGrav = 1; // how fast moveable solids should accelerate downwards
time = 1;

// sound_loop(sndMusicTest);

if (global.gameStart) scrInitLevel();

