function scrDebugWarpToLevel(n) {
    show_debug_message("TEMPDEBUG3 scrDebugWarpToLevel called n=" + string(n) + " currentRoom=" + string(room) + " t=" + string(instance_exists(oGame) ? oGame.time : -1));
    // debug: warp straight to world-level n (1-16, 16 = Olmec), same setup
    // scrWarpToOlmec() uses for a clean restart into the target room.
    // n also accepts sentinels for special levels/variants that aren't a
    // normal world-level number: -1 = Black Market, -2 = City of Gold (force
    // the same flags the real in-level secret trigger sets, then warp into a
    // representative level of the right world so the generator builds it).
    // -3 = "OLMEC" (the warp menu's only Olmec entry now - the old plain
    // n=16 entry was removed) - same Olmec room as n=16, but skips his
    // cosmetic intro alarm chain (sprite swaps/debris/worship conversions -
    // see scrSkipOlmecIntroNatural()) instead of waiting through it for real
    stopAllMusic();

    // debug: a deliberate warp (or a reset back into a locked level) is
    // meant to be a totally fresh run at the target level, not a
    // continuation of whatever happened before it - money, kills, stats,
    // wanted status, and any item picked up normally (not through the debug
    // menu's lock system) should all be wiped, exactly like starting a new
    // game does. scrClearGlobals() resets everything scrInitLevel/the HUD
    // read; then oDebugItemMenu's End Step reapply (gated by
    // global.debugReapplyLocks below) regrants only whichever items are
    // actually locked
    scrClearGlobals();

    global.tofu = true;
    global.gameStart = true;
    global.drawHUD = true;
    global.debugReapplyLocks = true;
    // debug: scrClearGlobals() gives Tunnel Man a reduced plife/bombs/rope -
    // a debug warp always wants full stats regardless of character mode
    global.plife = 4;
    global.bombs = 4;
    global.rope = 4;

    if (n == -1)
    {
        global.genBlackMarket = true;
        n = 6; // 2-2 - Black Market replaces a normal jungle room layout
    }
    else if (n == -2)
    {
        global.cityOfGold = true;
        n = 15; // 4-3 - City of Gold replaces a room inside a normal temple level
    }
    else if (n == -3)
    {
        // debug: RANDOMIZER - this used to be gated on "not global.
        // modRandomizer", back when a Randomizer-mode Olmec skipped his
        // camera-lock/intro unconditionally (leaving global.olmecMainOlmec
        // never set, so olmecFixHidden below had nothing to ever clear it -
        // a permanent black screen). oOlmec/Create_0.gml now only skips
        // that sequence for an Olmec swapped into an ORDINARY level by the
        // Randomizer's enemy-pool swap - his own real fight (global.
        // levelType==4) always runs the normal camera-lock/intro/worship-
        // conversion sequence and always designates a global.olmecMainOlmec,
        // Randomizer on or off, so this natural-skip setup is unconditional
        // again
        global.skipOlmecIntroNatural = true;
        // debug: set this here, before room_goto, not just in oOlmec's own
        // first Step - GameMaker draws the freshly-loaded room at least
        // once before any instance's Step event ever runs, showing the raw,
        // un-panned intro camera (statue + cavemen, no skip applied yet).
        // oOlmec/Step_0.gml's hook sets this too, but by then that first
        // frame has already rendered uncovered - confirmed via a
        // frame-by-frame video diff: the pre-skip camera tableau was
        // visible for exactly one frame on a death retry, even though every
        // Step-event-based log showed hidden=true throughout. oScreen
        // (persistent) carries this flag straight through the room
        // transition, so setting it before room_goto covers that frame too
        global.olmecFixHidden = true;
        n = 16;
    }

    global.currLevel = n;
    // debug: a warp straight from the title screen can happen before oTitle's
    // own startup alarm chain gets around to flipping canPause back on (it
    // defaults off during the splash sequence) - the room_goto below wipes
    // out oTitle (and its pending alarm) before that ever fires, leaving
    // oScreen (persistent) stuck with canPause=false for the rest of the run
    if (instance_exists(oScreen))
    {
        oScreen.canPause = true;

        // debug: this can also be triggered from the corner WARP dropdown
        // (oDebugItemMenu/Step_0.gml), which is reachable even while the
        // pause screen is up without going through either F1/F2 sub-panel -
        // unlike the dedicated BOMB-restart path in oScreen/Step_1.gml,
        // that click handler never resets paused/reactivates instances
        // first. Left stuck true, every hotkey gated on "not paused"
        // (SAVE STATE/LOAD STATE's F8/F9) silently stopped working in the
        // freshly-warped level until the player happened to press the
        // pause key again (which actually just unstuck this flag, read as
        // "pause" by muscle memory even though the engine saw it as the
        // unpause branch). Always land in a definitely-unpaused, fully
        // active state after a warp, regardless of which caller triggered it
        oScreen.paused = false;
        instance_activate_all();
    }
    if (n == 16) room_goto(rOlmec);
    else room_goto(rLevel);
}
