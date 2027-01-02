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

// debug: LOAD STATE's cross-level warp (scrLoadStateCrossLevel()) lands
// here - the room it just regenerated (from the saved seed/global state,
// same layout as when SAVE STATE ran) is done loading, so finish the
// restore started over there. Put debugSeedLocked/debugSeed back to
// whatever the SAVED snapshot itself had (global.ssGlobals - the warp
// deliberately overrode just these two, on top of the snapshot it had
// already applied, to force the exact reseed), then repoint
// ssSavedGenerationId at THIS fresh generation so scrLoadState()'s own
// "same generation" check passes and it runs its normal same-room restore
// (terrain/entities/Olmec/player) against what's actually here now
if (global.ssPendingCrossLevelLoad)
{
    global.ssPendingCrossLevelLoad = false;
    global.debugSeedLocked = variable_struct_get(global.ssGlobals, "debugSeedLocked");
    global.debugSeed = variable_struct_get(global.ssGlobals, "debugSeed");
    global.ssSavedGenerationId = global.ssGenerationId;
    scrLoadState();
}

