// debug: top-left item-spawn dropdown menu

// debug: draw on top of oScreen's black pause-overlay rectangle, not
// whatever GameMaker's default same-depth/creation-order tie-break would
// otherwise do - explicit instead of relying on that
depth = -1;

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
// debug: MOD SETTINGS' fixed-row list has grown past what fits the 240-tall
// GUI canvas at the normal 20px row height (11 rows now - the panel was
// already exactly at the limit at 9 rows@20px with zero spare room) - used
// in place of itemH for just that panel's fixed rows (not GAME SETTINGS,
// not any of the scrollable lists), see settingsPanelH/the srow loop in
// Draw_64.gml and Step_0.gml
modItemH = 16;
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
    ["SCEPTRE",        oSceptre,     sSceptreRight, 1, "Sceptre"],
    ["MACHINE GUN",    oMachineGun,  sMachineGunRight, 1, "Machine Gun"],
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

// debug: every trigger site sets global.debugReapplyLocks=true in the same
// Step as its own room_goto() call - but room_goto doesn't actually switch
// rooms until the current frame's events finish, so oDebugItemMenu's own
// End Step (Step_2.gml, which consumes the flag) still sees the OLD room's
// oPlayer1 that same frame and would waste the grant on an instance that's
// about to be destroyed by the transition (confirmed: items never showed
// up in the hub because of this). global.debugReapplyLocksPending defers
// consumption by a full frame - Step_2.gml moves the flag here instead of
// consuming it immediately, then consumes THIS on the following frame,
// once the room transition (if any) has already completed
global.debugReapplyLocksPending = false;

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

// MOD SETTINGS - opened with F1 from the pause menu instead of a clickable
// gear icon (see oScreen/KeyPress_112.gml). Rebuilds the fullscreen/volume/
// key-rebind controls vanilla had (settings.cfg/keys.cfg were already read
// by scrInit(), but nothing in this port ever wrote or exposed them - see
// scrSaveSettingsCfg()/scrSaveKeysCfg() for why) as an in-menu panel
// instead of the separate rKeyConfig/rJoyConfig rooms, which had no way to
// reach them either (oKeyConfigButton/oJoyConfigButton were never placed
// in any room).
//
// debug: split into two panels per request - F1 GAME SETTINGS (display/
// audio/keybindings, oScreen/KeyPress_112.gml) and F2 MOD SETTINGS (god
// mode/infinite mattock/etc, oScreen/KeyPress_113.gml), mutually exclusive
// like KEYBOARD/GAMEPAD already were. Both share the row-hover/scroll state
// below and the layout math in Draw_64.gml/Step_0.gml, which branches on
// whichever one is actually open.
gameSettingsOpen = false;
modSettingsOpen = false;
// debug: edge-detection for the GAME SPEED/room_speed decoupling at the
// top of Step_0.gml (item-spawn/WARP dropdowns only, while actually live -
// see that file's own comment) - starts false since neither is open yet
menuWasOpen = false;
settingsHoverRow = -1;
// debug: true when the mouse is specifically over the little rebindable
// hotkey box on the right side of SAVE STATE/LOAD STATE/HIDE UI's row (not
// just anywhere in the row) - see the hover-highlight fill in Draw_64.gml
// and its own detection in Step_0.gml, right after settingsHoverRow
settingsHoverKeyBox = false;
settingsScrollOffset = 0;
settingsVisibleRows = 7;
// debug: MOD SETTINGS' own fixed-row list - separate from
// settingsScrollOffset above (that one's for GAME SETTINGS' KEYBOARD/
// GAMEPAD rebind list specifically). Needed once MOD SETTINGS grew past
// what fits in one screenful (reported cut off at both top and bottom) -
// see the modVisibleRowCount/modMaxScroll comment in Step_0.gml
modSettingsScrollOffset = 0;

// debug: -1 = inactive. Counts down to 0, then calls scrApplyBorderless()
// once - used only when turning BORDERLESS on while real exclusive
// FULLSCREEN was active, to apply it a frame late instead of in the same
// frame as window_set_fullscreen(false) (see Step_0.gml's BORDERLESS
// toggle for why)
borderlessApplyDelay = -1;
settingsItemW = 240; // debug: centered panel is wider than the old corner box - room for two half-width KEYBOARD/GAMEPAD columns

// KEYBOARD/GAMEPAD rebind lists are two collapsible buttons side by side,
// mutually exclusive (opening one closes the other - see Step_0.gml) rather
// than one long always-expanded flat list, so the panel doesn't tower over
// this game's 320x240 GUI space
keyboardOpen = false;
gamepadOpen = false;
settingsHoverKeyboardBtn = false;
settingsHoverGamepadBtn = false;
settingsHoverListRow = -1;

// rebindWaitingKey is -1 (not rebinding) or an index into keyCatalog - the
// actual key capture happens in the KeyPress_1 (Any Key) event, since Step
// can't reliably tell which key was just pressed. rebindWaitingPad is the
// gamepad equivalent, captured in Step via scrCheckAnyGamepadButton() since
// there's no "any gamepad button" event. The two are mutually exclusive.
rebindWaitingKey = -1;
rebindWaitingPad = -1;

// {label, global var name} - variable_global_get/set reads/writes this by
// name so this doesn't need a switch/if-chain like oKeyConfig/oJoyConfig's
// KeyPress_1/Step_0 did. FLARE is left out - flares aren't used any more
// (see scrClearGlobals - global.flares is a dead value), so there's nothing
// for a flare rebind to actually do.
keyCatalog = [
    ["UP",       "keyUpVal"],
    ["DOWN",     "keyDownVal"],
    ["LEFT",     "keyLeftVal"],
    ["RIGHT",    "keyRightVal"],
    ["JUMP",     "keyJumpVal"],
    ["ACTION",   "keyAttackVal"],
    ["SWITCH",   "keyItemVal"],
    ["RUN",      "keyRunVal"],
    ["BOMB",     "keyBombVal"],
    ["ROPE",     "keyRopeVal"],
    ["PURCHASE", "keyPayVal"],
];

joyCatalog = [
    ["JUMP",     "joyJumpVal"],
    ["ACTION",   "joyAttackVal"],
    ["SWITCH",   "joyItemVal"],
    ["RUN",      "joyRunVal"],
    ["BOMB",     "joyBombVal"],
    ["ROPE",     "joyRopeVal"],
    ["PURCHASE", "joyPayVal"],
];

// GAME SETTINGS (F1) row layout - display/audio, plus KEYBOARD/GAMEPAD
// (their own collapsible lists below the fixed rows - keyCatalog/
// joyCatalog, indexed directly into their own array instead of through a
// shared flat offset)
gameRowFullscreen = 0;
gameRowBorderless = 1;
// debug: moved here (right under BORDERLESS FULLSCREEN) from MOD SETTINGS
// per request - it's a display/UI toggle like the rest of this panel, not
// a practice/cheat one. Its hotkey (keyHideUIVal) and rebind sentinel (-4)
// are unchanged - KeyPress_1.gml and the "not (gameSettingsOpen or
// modSettingsOpen)" gate in Step_0.gml already keyed off rebindWaitingKey
// alone, not which panel set it, so nothing else needed to change for the
// hotkey to keep working here
gameRowHideUI = 2;
gameRowScale = 3;
gameRowMusicVol = 4;
gameRowSoundVol = 5;
gameSettingsFixedRowCount = 6;

// MOD SETTINGS (F2) row layout - practice/cheat toggles, no KEYBOARD/
// GAMEPAD section below these
//
// debug: SAVE STATE/LOAD STATE are pinned to the LAST two rows on purpose -
// any new toggle added later goes right before them (bump its own number in,
// shift modRowSaveState/modRowLoadState/modSettingsFixedRowCount up by one),
// never after. GAME SPEED (modRowSpeedHack) must stay DIRECTLY above SAVE
// STATE (no other row between them) - a new toggle added later goes before
// modRowSpeedHack, not between it and modRowSaveState
// debug: SHOW GAME OVER/OLMEC SPAWNS moved to the first two rows per
// request - everything else keeps its prior relative order, just shifted
// down by two
modRowShowGameOver = 0;
modRowOlmecNoSpawn = 1;
modRowGodMode = 2;
// debug: right under GOD MODE per an earlier request - was row 6
modRowInfiniteSupplies = 3;
modRowInfiniteMattock = 4;
modRowTeleportDown = 5;
modRowHardMode = 6;
// debug: single on/off switch for the whole randomizer mod (cosmetic tile
// reskin, enemy-type swap, equal-odds crates, random shop pools - see each
// one's own comment at its actual hook) - deliberately one flag, not one
// toggle per piece, per request. Right under HARD MODE per an earlier
// request - was row 8
modRowRandomizer = 7;
modRowSpeedHack = 8;
modRowSaveState = 9;
modRowLoadState = 10;
modSettingsFixedRowCount = 11;
