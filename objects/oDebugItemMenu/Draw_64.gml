// debug: draw the watermark title + item-spawn dropdown
draw_set_font(global.myFontSmall);
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_alpha(0.4);
draw_set_color(c_white);
draw_text(display_get_gui_width()/2, 2, "SPELUNKY CLASSIC - PRACTICE MOD");
draw_set_alpha(1);
draw_set_halign(fa_left);

// ITEMS/WARP - hidden entirely while either SETTINGS panel is open (replaces
// them instead of overlaying on top, per request), not just not-clickable
// (see Step_0.gml)
if (not gameSettingsOpen and not modSettingsOpen)
{
    draw_set_color(hoverHeader ? c_dkgray : c_black);
    draw_set_alpha(0.7);
    draw_rectangle(menuX, menuY, menuX + (open ? itemW : itemHeaderW), menuY + headerH, false);
    draw_set_alpha(1);
    draw_set_color(open ? c_yellow : c_white);
    draw_text(menuX + 4, menuY + 3, open ? "ITEMS ^" : "ITEMS v");

    if (open)
    {
        var n = array_length(catalog);
        var shown = min(n, visibleRows);

        draw_set_color(c_black);
        draw_set_alpha(0.8);
        draw_rectangle(menuX, menuY + headerH, menuX + itemW, menuY + headerH + shown*itemH, false);
        draw_set_alpha(1);

        var removeX0 = menuX + itemW - removeW;
        var lockX0 = removeX0 - lockW;

        for (var row = 0; row < shown; row += 1)
        {
            var i = scrollOffset + row;
            var rowY = menuY + headerH + row*itemH;
            var entry = catalog[i];
            var isHoverRow = (i == hoverIndex or i == hoverLock or i == hoverRemove);

            draw_set_color(isHoverRow ? c_dkgray : c_black);
            draw_rectangle(menuX, rowY, menuX + itemW, rowY + itemH, false);

            draw_set_color(c_white);
            draw_sprite(entry[2], 0, menuX + 10, rowY + itemH/2);
            draw_text(menuX + 22, rowY + 3, entry[0]);

            // lock icon: gray/open = unlocked, yellow/closed = locked
            draw_set_color(c_white);
            draw_sprite(locked[i] ? sDebugLockLocked : sDebugLockOpen, 0, lockX0 + lockW/2 - 8, rowY + itemH/2 - 8);

            draw_set_color(i == hoverRemove ? c_white : c_red);
            draw_set_halign(fa_center);
            draw_text(removeX0 + removeW/2, rowY + 3, "X");
            draw_set_halign(fa_left);
        }
    }

    // WARP section - jump straight to any world-level
    draw_set_color(hoverWarpHeader ? c_dkgray : c_black);
    draw_set_alpha(0.7);
    draw_rectangle(menuX, warpMenuY, menuX + (warpOpen ? warpItemW : warpHeaderW), warpMenuY + headerH, false);
    draw_set_alpha(1);
    draw_set_color(warpOpen ? c_yellow : c_white);
    draw_text(menuX + 4, warpMenuY + 3, warpOpen ? "WARP ^" : "WARP v");

    if (warpOpen)
    {
        draw_set_color(c_black);
        draw_set_alpha(0.8);
        draw_rectangle(menuX, warpMenuY + headerH, menuX + warpItemW, warpMenuY + headerH + warpShown*itemH, false);
        draw_set_alpha(1);

        var warpLockX0 = menuX + warpItemW - warpLockW;

        for (var wrow = 0; wrow < warpShown; wrow += 1)
        {
            var wi = warpScrollOffset + wrow;
            var wrowY = warpMenuY + headerH + wrow*itemH;
            var isWarpHoverRow = (wi == warpHoverIndex or wi == warpHoverLock);

            draw_set_color(isWarpHoverRow ? c_dkgray : c_black);
            draw_rectangle(menuX, wrowY, menuX + warpItemW, wrowY + itemH, false);

            if (wi == 0)
            {
                // SEED row - lock the current level layout for repeated
                // practice, or click to type a specific seed number
                if (seedEditing)
                {
                    draw_set_color(c_yellow);
                    var _cursor = (current_time div 500) mod 2 == 0 ? "_" : "";
                    draw_text(menuX + 4, wrowY + 3, "SEED: " + seedEditText + _cursor);
                }
                else
                {
                    draw_set_color(global.debugSeedLocked ? c_yellow : c_white);
                    draw_text(menuX + 4, wrowY + 3, "SEED: " + (global.debugSeedLocked ? string(global.debugSeed) : "RANDOM"));
                }

                draw_set_color(c_white);
                draw_sprite(global.debugSeedLocked ? sDebugLockLocked : sDebugLockOpen, 0, warpLockX0 + warpLockW/2 - 8, wrowY + itemH/2 - 8);
            }
            else
            {
                var wentry = warpCatalog[wi - 1];
                var lvl = wentry[1];

                draw_set_color(c_white);
                draw_text(menuX + 4, wrowY + 3, wentry[0]);

                draw_set_color(c_white);
                draw_sprite(global.debugLockedLevel == lvl ? sDebugLockLocked : sDebugLockOpen, 0, warpLockX0 + warpLockW/2 - 8, wrowY + itemH/2 - 8);
            }
        }
    }
}

// GAME SETTINGS (F1) / MOD SETTINGS (F2) - centered on screen, mutually
// exclusive, opened/closed with F1/F2 from the pause menu (oScreen/
// KeyPress_112.gml, oScreen/KeyPress_113.gml). Replaces ITEMS/WARP and the
// normal pause info entirely while either is open (see the guard above, and
// oScreen/Draw_64.gml) instead of floating a small corner box over
// everything. KEYBOARD/GAMEPAD (GAME SETTINGS only) are two collapsible
// buttons side by side, mutually exclusive - see the comment on
// keyboardOpen/gamepadOpen in Create_0.gml.
if (gameSettingsOpen or modSettingsOpen)
{
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var settingsHalfW = settingsItemW / 2;
    var fixedRowCount = gameSettingsOpen ? gameSettingsFixedRowCount : modSettingsFixedRowCount;

    // debug: KEYBOARD/GAMEPAD rebind lists only exist under GAME SETTINGS -
    // MOD SETTINGS has no list section below its fixed rows
    var activeList = (gameSettingsOpen and keyboardOpen) ? keyCatalog : ((gameSettingsOpen and gamepadOpen) ? joyCatalog : -1);
    var listRowsFit = max(1, floor((_gh - (headerH*3 + fixedRowCount*itemH + itemH + 8)) / itemH));
    var listShown = (activeList == -1) ? 0 : min(array_length(activeList), min(settingsVisibleRows, listRowsFit));

    var settingsPanelH = headerH + fixedRowCount*itemH + itemH + (gameSettingsOpen ? (headerH + listShown*itemH) : 0) + itemH;
    var settingsMenuX = (_gw - settingsItemW) / 2;
    var settingsMenuY = (_gh - settingsPanelH) / 2;
    // debug: "KEYBINDINGS" label sits in its own row directly above the
    // KEYBOARD/GAMEPAD buttons (requested) - not clickable itself. Only
    // meaningful under GAME SETTINGS.
    var settingsLabelY = settingsMenuY + headerH + fixedRowCount*itemH;
    var settingsBtnY = settingsLabelY + itemH;
    var settingsListY = settingsBtnY + headerH;

    draw_set_color(c_black);
    draw_set_alpha(0.85);
    draw_rectangle(settingsMenuX, settingsMenuY, settingsMenuX + settingsItemW, settingsMenuY + settingsPanelH, false);
    draw_set_alpha(1);

    draw_set_color(c_yellow);
    draw_text(settingsMenuX + 4, settingsMenuY + 3, gameSettingsOpen ? "GAME SETTINGS (F1)" : "MOD SETTINGS (F2)");

    for (var srow = 0; srow < fixedRowCount; srow += 1)
    {
        var srowY = settingsMenuY + headerH + srow*itemH;

        draw_set_color((srow == settingsHoverRow) ? c_dkgray : c_black);
        draw_rectangle(settingsMenuX, srowY, settingsMenuX + settingsItemW, srowY + itemH, false);

        if (gameSettingsOpen)
        {
            if (srow == gameRowFullscreen)
            {
                draw_set_color(global.fullscreen ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "FULLSCREEN: " + (global.fullscreen ? "ON" : "OFF"));
            }
            else if (srow == gameRowBorderless)
            {
                draw_set_color(global.borderless ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "BORDERLESS FULLSCREEN: " + (global.borderless ? "ON" : "OFF"));
            }
            else if (srow == gameRowScale)
            {
                draw_set_color(c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "- WINDOW SIZE: " + string(global.screenScale) + "X +");
            }
            else if (srow == gameRowMusicVol)
            {
                draw_set_color(c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "- MUSIC VOL: " + string(global.musicVol) + " +");
            }
            else if (srow == gameRowSoundVol)
            {
                draw_set_color(c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "- SOUND VOL: " + string(global.soundVol) + " +");
            }
        }
        else
        {
            if (srow == modRowInfiniteMattock)
            {
                draw_set_color(global.infiniteMattock ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "INFINITE MATTOCK: " + (global.infiniteMattock ? "ON" : "OFF"));
            }
            else if (srow == modRowGodMode)
            {
                draw_set_color(global.godMode ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "GOD MODE: " + (global.godMode ? "ON" : "OFF"));
            }
            else if (srow == modRowTeleportDown)
            {
                draw_set_color(global.allowDownTeleport ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "TELEPORT DOWN: " + (global.allowDownTeleport ? "ON" : "OFF"));
            }
            else if (srow == modRowSpeedHack)
            {
                draw_set_color((global.gameSpeedMult != 1) ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "- GAME SPEED: " + string(global.gameSpeedMult) + "X +");
            }
            else if (srow == modRowHardMode)
            {
                draw_set_color(global.hardMode ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "HARD MODE: " + (global.hardMode ? "ON" : "OFF"));
            }
            else if (srow == modRowSaveState)
            {
                // the hotkey lives on the same row, right side - left side
                // click = save, right side (over the key label) = rebind it,
                // see the matching split in Step_0.gml
                draw_set_color(instance_exists(oPlayer1) ? c_white : c_dkgray);
                draw_text(settingsMenuX + 4, srowY + 3, "SAVE STATE");
                draw_set_color(rebindWaitingKey == -2 ? c_yellow : c_white);
                draw_text(settingsMenuX + settingsItemW - 44, srowY + 3, rebindWaitingKey == -2 ? "..." : scrGetKey(global.keySaveStateVal));
            }
            else if (srow == modRowLoadState)
            {
                var _canLoad = global.ssValid and instance_exists(oLevel) and oLevel.id == global.ssLevelId and global.currLevel == global.ssCurrLevel and instance_exists(oPlayer1);
                draw_set_color(_canLoad ? c_yellow : c_dkgray);
                draw_text(settingsMenuX + 4, srowY + 3, "LOAD STATE");
                draw_set_color(rebindWaitingKey == -3 ? c_yellow : c_white);
                draw_text(settingsMenuX + settingsItemW - 44, srowY + 3, rebindWaitingKey == -3 ? "..." : scrGetKey(global.keyLoadStateVal));
            }
            else if (srow == modRowOlmecNoSpawn)
            {
                draw_set_color(global.olmecNoSpawn ? c_yellow : c_white);
                draw_text(settingsMenuX + 4, srowY + 3, "OLMEC SPAWNS: " + (global.olmecNoSpawn ? "OFF" : "ON"));
            }
            else if (srow == modRowShowGameOver)
            {
                draw_set_color(global.showGameOver ? c_white : c_yellow);
                draw_text(settingsMenuX + 4, srowY + 3, "SHOW GAME OVER: " + (global.showGameOver ? "ON" : "OFF"));
            }
        }
    }

    if (gameSettingsOpen)
    {
        draw_set_color(c_ltgray);
        draw_text(settingsMenuX + 4, settingsLabelY + 3, "KEYBINDINGS");

        draw_set_color(settingsHoverKeyboardBtn ? c_dkgray : c_black);
        draw_rectangle(settingsMenuX, settingsBtnY, settingsMenuX + settingsHalfW, settingsBtnY + headerH, false);
        draw_set_color(settingsHoverGamepadBtn ? c_dkgray : c_black);
        draw_rectangle(settingsMenuX + settingsHalfW, settingsBtnY, settingsMenuX + settingsItemW, settingsBtnY + headerH, false);

        draw_set_halign(fa_center);
        draw_set_color(keyboardOpen ? c_yellow : c_white);
        draw_text(settingsMenuX + settingsHalfW/2, settingsBtnY + 3, "KEYBOARD " + (keyboardOpen ? "^" : "v"));
        draw_set_color(gamepadOpen ? c_yellow : c_white);
        draw_text(settingsMenuX + settingsHalfW + settingsHalfW/2, settingsBtnY + 3, "GAMEPAD " + (gamepadOpen ? "^" : "v"));
        draw_set_halign(fa_left);

        if (activeList != -1)
        {
            draw_set_color(c_black);
            draw_set_alpha(0.4);
            draw_rectangle(settingsMenuX, settingsListY, settingsMenuX + settingsItemW, settingsListY + listShown*itemH, false);
            draw_set_alpha(1);

            for (var lrow = 0; lrow < listShown; lrow += 1)
            {
                var li = settingsScrollOffset + lrow;
                var lrowY = settingsListY + lrow*itemH;
                var lentry = activeList[li];
                var _waiting = keyboardOpen ? (rebindWaitingKey == li) : (rebindWaitingPad == li);

                draw_set_color((li == settingsHoverListRow) ? c_dkgray : c_black);
                draw_rectangle(settingsMenuX, lrowY, settingsMenuX + settingsItemW, lrowY + itemH, false);

                draw_set_color(_waiting ? c_yellow : c_white);
                if (keyboardOpen)
                {
                    draw_text(settingsMenuX + 4, lrowY + 3, lentry[0] + ": " + (_waiting ? "PRESS KEY" : scrKeyName(variable_global_get(lentry[1]))));
                }
                else
                {
                    draw_text(settingsMenuX + 4, lrowY + 3, lentry[0] + ": " + (_waiting ? "PRESS BTN" : scrJoyName(variable_global_get(lentry[1]))));
                }
            }
        }
    }

    draw_set_color(c_ltgray);
    draw_set_halign(fa_center);
    draw_text(settingsMenuX + settingsItemW/2, settingsMenuY + settingsPanelH - itemH + 3, (gameSettingsOpen ? "F1" : "F2") + " - BACK TO PAUSE MENU");
    draw_set_halign(fa_left);
}

draw_set_valign(fa_top);

// debug: the game hides the system cursor (window_set_cursor(cr_none) in
// scrInit), so draw a visible marker at the mouse position for this menu -
// faded out after a few seconds of no movement so it doesn't clutter the screen
if (mouseIdleTimer < game_get_speed(gamespeed_fps) * 3)
{
    var mgx = device_mouse_x_to_gui(0);
    var mgy = device_mouse_y_to_gui(0);
    draw_set_color(c_red);
    draw_set_alpha(1);
    draw_line_width(mgx - 5, mgy, mgx + 5, mgy, 2);
    draw_line_width(mgx, mgy - 5, mgx, mgy + 5, 2);
}
