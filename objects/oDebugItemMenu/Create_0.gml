// debug: top-left item-spawn dropdown menu

open = false;
hoverIndex = -1;
hoverRemove = -1;
hoverLock = -1;
hoverHeader = false;
hoverWarpHeader = false;

mouseLastX = -9999;
mouseLastY = -9999;
mouseIdleTimer = 0;

menuX = 4;
menuY = 44; // debug: below the real HUD's icon row (health/bombs/rope/money at y=8, held-item/accessory icons at y=24), which it used to overlap
itemW = 190;
itemHeaderW = 70; // debug: collapsed-header width, just big enough for "ITEMS v"
itemH = 20;
headerH = 20;
removeW = 16;
lockW = 14;
visibleRows = 7;
scrollOffset = 0;

// {name, object to spawn, icon sprite, kind, internal type string}
// kind 0 = consumable/equip item (goes through scrStealItem), 1 = held weapon
// type matches the .type string scrStealItem/scrDropItem use internally
// names are ALL CAPS because global.myFontSmall has no lowercase glyphs
catalog = [
    ["JETPACK",        oJetpack,     sJetpackRight, 0, "Jetpack"],
    ["CAPE",           oCapePickup,  sCape,         0, "Cape"],
    ["MATTOCK",        oMattock,     sMattockRight, 1, "Mattock"],
    ["TELEPORTER",     oTeleporter,  sTeleporter,   1, "Teleporter"],
    ["STICKY BOMBS",   oPaste,       sPaste,        0, "Paste"],
    ["BOMB BOX (+12)", oBombBox,     sBombBox,      0, "Bomb Box"],
    ["BOMB BAG (+3)",  oBombBag,     sBombBag,      0, "Bomb Bag"],
    ["COMPASS",        oCompass,     sCompass,      0, "Compass"],
    ["ANKH",           oAnkh,        sAnkh,         0, "Ankh"],
    ["PARACHUTE",      oParaPickup,  sParaPickup,   0, "Parachute"],
    ["SPECTACLES",     oSpectacles,  sSpectacles,   0, "Spectacles"],
    ["GLOVES",         oGloves,      sGlove,        0, "Gloves"],
    ["PITCHER'S MITT", oMitt,        sMitt,         0, "Mitt"],
    ["SPRING SHOES",   oSpringShoes, sSpringShoes,  0, "Spring Shoes"],
    ["SPIKE SHOES",    oSpikeShoes,  sSpikeShoes,   0, "Spike Shoes"],
    ["JORDANS",        oJordans,     sJordans,      0, "Jordans"],
    ["UDJAT EYE",      oUdjatEye,    sUdjatEye,     0, "Udjat Eye"],
    ["CROWN",          oCrown,       sCrown,        0, "Crown"],
    ["KAPALA",         oKapala,      sKapala,       0, "Kapala"],
    ["ROPE PILE (+3)", oRopePile,    sRopePile,     0, "Rope Pile"],
    ["MACHETE",        oMachete,     sMacheteRight, 1, "Machete"],
    ["PISTOL",         oPistol,      sPistolRight,  1, "Pistol"],
    ["WEB CANNON",     oWebCannon,   sWebCannonR,   1, "Web Cannon"],
    ["SHOTGUN",        oShotgun,     sShotgunRight, 1, "Shotgun"],
    ["BOW",            oBow,         sBowRight,     1, "Bow"],
];

// lock[i] == true means scrDebugGiveItem(i) is automatically reapplied after
// every death/respawn - gray lock icon = unlocked, yellow = locked
locked = array_create(array_length(catalog), false);

// WARP section - jump straight to any world-level (1-1 .. 4-4, 4-4 = Olmec)
warpOpen = false;
warpHoverIndex = -1;
warpHoverLock = -1;
warpScrollOffset = 0;
warpVisibleRows = 10;
warpItemW = 152; // debug: wide enough for "SEED: -1234567890" (17 chars @ 8px) plus the lock icon
warpHeaderW = 60; // debug: collapsed-header width, just big enough for "WARP v"
warpLockW = 14;
warpMenuY = 0;
warpShown = 0;

// -1/-2/-3 are sentinels scrDebugWarpToLevel() special-cases for levels that
// aren't a normal world-level number - see its own comment for what each does
warpCatalog = [["OLMEC", -3], ["BLACK MARKET", -1], ["CITY OF GOLD", -2]];
for (var _w = 1; _w <= 4; _w += 1)
{
    for (var _l = 1; _l <= 4; _l += 1)
    {
        if (_w == 4 and _l == 4) continue;
        array_push(warpCatalog, [string(_w) + "-" + string(_l), (_w-1)*4 + _l]);
    }
}

// global.debugLockedLevel is 0 (none) or a single world-level (1-16) - dying
// anywhere while a level is locked instantly restarts back into THAT level
// instead of showing Game Over, regardless of which level you actually died
// on. Locking a level unlocks whichever one was locked before (mutually
// exclusive, only one "pinned" level at a time) - checked from oGame/Step_0.gml
global.debugLockedLevel = 0;

// true only on the oPlayer1 instance created right after an actual death or
// a fresh game start from the hub - locked items should only be regranted
// then, not on normal level-to-level progression (otherwise stackable items
// like Bomb Box/Rope Pile get re-added every single level)
global.debugReapplyLocks = false;

// SEED - row 0 of the WARP list (above OLMEC). global.debugSeed is captured
// fresh (for display) every time scrInitLevel() generates a level, unless
// global.debugSeedLocked is true, in which case that stored seed is
// force-reapplied instead so the exact same layout regenerates - lets you
// either lock the current layout for repeated practice, or type in a
// specific seed to return to a known one
global.debugSeed = 0;
global.debugSeedLocked = false;
seedEditing = false;
seedEditText = "";
