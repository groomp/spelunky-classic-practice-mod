// debug: handle clicks on the item-spawn dropdown

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

if (mx == mouseLastX and my == mouseLastY)
{
    mouseIdleTimer += 1;
}
else
{
    mouseIdleTimer = 0;
    mouseLastX = mx;
    mouseLastY = my;
}

// ITEMS/WARP - hidden entirely while SETTINGS is open (see Draw_64.gml), so
// their hover/click targets are suppressed too instead of sitting invisibly
// underneath the centered settings panel
var overHeader = false;
var overWarpHeader = false;
hoverHeader = false;
hoverWarpHeader = false;

var n = array_length(catalog);
var maxScroll = max(0, n - visibleRows);
var shown = min(n, visibleRows);
warpMenuY = menuY + headerH + (open ? shown*itemH : 0) + 4;

if (not settingsOpen)
{
    overHeader = (mx >= menuX and mx <= menuX + (open ? itemW : itemHeaderW) and my >= menuY and my <= menuY + headerH);
    hoverHeader = overHeader;

    // WARP header sits directly under whatever the ITEMS section is currently showing
    overWarpHeader = (mx >= menuX and mx <= menuX + (warpOpen ? warpItemW : warpHeaderW) and my >= warpMenuY and my <= warpMenuY + headerH);
    hoverWarpHeader = overWarpHeader;
}

// MOD SETTINGS panel - centered on screen, opened/closed with F1 (oScreen/
// KeyPress_112.gml) instead of a clickable header. KEYBOARD/GAMEPAD are two
// collapsible buttons side by side, mutually exclusive (opening one closes
// the other) - showing both full rebind lists at once doesn't fit in this
// game's 320x240 GUI space.
var gw = display_get_gui_width();
var gh = display_get_gui_height();
var settingsHalfW = settingsItemW / 2;

var activeList = keyboardOpen ? keyCatalog : (gamepadOpen ? joyCatalog : -1);
var listRowsFit = max(1, floor((gh - (headerH*3 + settingsFixedRowCount*itemH + itemH + 8)) / itemH));
var listShown = (activeList == -1) ? 0 : min(array_length(activeList), min(settingsVisibleRows, listRowsFit));
var settingsMaxScroll = (activeList == -1) ? 0 : max(0, array_length(activeList) - listShown);

var settingsPanelH = headerH + settingsFixedRowCount*itemH + itemH + headerH + listShown*itemH + itemH;
var settingsMenuX = (gw - settingsItemW) / 2;
var settingsMenuY = (gh - settingsPanelH) / 2;
// debug: the "KEYBINDINGS" label sits in its own row directly above the
// KEYBOARD/GAMEPAD buttons, not clickable itself
var settingsLabelY = settingsMenuY + headerH + settingsFixedRowCount*itemH;
var settingsBtnY = settingsLabelY + itemH;
var settingsListY = settingsBtnY + headerH;

settingsHoverRow = -1;
settingsHoverKeyboardBtn = false;
settingsHoverGamepadBtn = false;
settingsHoverListRow = -1;
if (settingsOpen)
{
    if (activeList != -1)
    {
        if (mouse_wheel_up()) settingsScrollOffset = max(0, settingsScrollOffset - 1);
        if (mouse_wheel_down()) settingsScrollOffset = min(settingsMaxScroll, settingsScrollOffset + 1);
    }

    for (var srow = 0; srow < settingsFixedRowCount; srow += 1)
    {
        var srowY = settingsMenuY + headerH + srow*itemH;
        if (mx >= settingsMenuX and mx < settingsMenuX + settingsItemW and my >= srowY and my < srowY + itemH)
        {
            settingsHoverRow = srow;
        }
    }

    if (mx >= settingsMenuX and mx < settingsMenuX + settingsHalfW and my >= settingsBtnY and my < settingsBtnY + headerH)
    {
        settingsHoverKeyboardBtn = true;
    }
    else if (mx >= settingsMenuX + settingsHalfW and mx < settingsMenuX + settingsItemW and my >= settingsBtnY and my < settingsBtnY + headerH)
    {
        settingsHoverGamepadBtn = true;
    }

    if (activeList != -1)
    {
        for (var lrow = 0; lrow < listShown; lrow += 1)
        {
            var lrowY = settingsListY + lrow*itemH;
            if (mx >= settingsMenuX and mx < settingsMenuX + settingsItemW and my >= lrowY and my < lrowY + itemH)
            {
                settingsHoverListRow = settingsScrollOffset + lrow;
            }
        }
    }
}

var wn = array_length(warpCatalog);
// row 0 of the WARP list is the SEED control (above OLMEC); rows 1..wn map
// to warpCatalog[0..wn-1]
var warpTotalRows = wn + 1;
// clamp to however many rows actually fit on the 240-tall GUI canvas below the
// header, so the list never draws/hit-tests rows that are off-screen
var warpRowsFit = max(1, floor((240 - (warpMenuY + headerH)) / itemH));
warpShown = min(warpTotalRows, min(warpVisibleRows, warpRowsFit));
var warpMaxScroll = max(0, warpTotalRows - warpShown);

hoverIndex = -1;
hoverRemove = -1;
hoverLock = -1;
if (open and not settingsOpen)
{
    if (mouse_wheel_up()) scrollOffset = max(0, scrollOffset - 1);
    if (mouse_wheel_down()) scrollOffset = min(maxScroll, scrollOffset + 1);

    var removeX0 = menuX + itemW - removeW;
    var lockX0 = removeX0 - lockW;
    for (var row = 0; row < shown; row += 1)
    {
        var i = scrollOffset + row;
        var rowY = menuY + headerH + row*itemH;
        if (my >= rowY and my < rowY + itemH)
        {
            if (mx >= removeX0 and mx <= menuX + itemW) hoverRemove = i;
            else if (mx >= lockX0 and mx < removeX0) hoverLock = i;
            else if (mx >= menuX and mx < lockX0) hoverIndex = i;
        }
    }
}

warpHoverIndex = -1;
warpHoverLock = -1;
if (warpOpen and not settingsOpen)
{
    if (mouse_wheel_up()) warpScrollOffset = max(0, warpScrollOffset - 1);
    if (mouse_wheel_down()) warpScrollOffset = min(warpMaxScroll, warpScrollOffset + 1);

    var warpLockX0 = menuX + warpItemW - warpLockW;
    for (var wrow = 0; wrow < warpShown; wrow += 1)
    {
        var wi = warpScrollOffset + wrow;
        var wrowY = warpMenuY + headerH + wrow*itemH;
        if (my >= wrowY and my < wrowY + itemH)
        {
            if (mx >= warpLockX0 and mx <= menuX + warpItemW) warpHoverLock = wi;
            else if (mx >= menuX and mx < warpLockX0) warpHoverIndex = wi;
        }
    }
}

// SEED text-entry mode - built-in in-menu field instead of an OS dialog.
var leftClick = mouse_check_button_pressed(mb_left);
if (seedEditing)
{
    // debug: Ctrl+C/Ctrl+V for the seed field - copy/paste a seed number in
    // or out instead of only being able to type it digit by digit
    if (keyboard_check(vk_control) and keyboard_check_pressed(ord("C")))
    {
        clipboard_set_text(seedEditText);
    }

    var _kstr = keyboard_string;
    if (keyboard_check(vk_control) and keyboard_check_pressed(ord("V")))
    {
        // pasted text goes through the exact same digit/leading-dash filter
        // and 10-char cap as typed characters below, just sourced from the
        // clipboard instead of keyboard_string
        _kstr += clipboard_get_text();
    }
    if (string_length(_kstr) > 0)
    {
        for (var ci = 1; ci <= string_length(_kstr); ci += 1)
        {
            var _ch = string_char_at(_kstr, ci);
            if ((_ch >= "0" and _ch <= "9") and string_length(seedEditText) < 10)
            {
                seedEditText += _ch;
            }
            else if (_ch == "-" and string_length(seedEditText) == 0)
            {
                seedEditText += _ch;
            }
        }
        keyboard_string = "";
    }

    if (keyboard_check_pressed(vk_backspace) and string_length(seedEditText) > 0)
    {
        seedEditText = string_delete(seedEditText, string_length(seedEditText), 1);
    }

    // clicking the lock while typing confirms, same as pressing Enter
    if (keyboard_check_pressed(vk_enter) or (leftClick and warpHoverLock == 0))
    {
        global.debugSeed = (string_length(seedEditText) > 0 and seedEditText != "-") ? real(seedEditText) : 0;
        global.debugSeedLocked = true;
        seedEditing = false;
        leftClick = false; // consumed - don't also run the click handler below
    }
    else if (keyboard_check_pressed(vk_escape))
    {
        seedEditing = false;
    }
    else if (leftClick and warpHoverIndex != 0)
    {
        // debug: clicked anywhere other than the seed row itself (a
        // different warp entry, the WARP header, ITEMS, empty space) -
        // cancel instead of silently swallowing the click, which used to
        // leave the field stuck open forever since nothing else closed it.
        // Falls through so this same click still does its own normal thing
        // below (open/close a menu, pick a different warp, etc.)
        seedEditing = false;
    }
    else if (leftClick)
    {
        // clicked the seed row's own text again while already editing - stay in edit mode
        leftClick = false;
    }
}

if (leftClick)
{
    if (overHeader)
    {
        open = not open;
        if (open)
        {
            scrollOffset = 0;
            warpOpen = false;
            settingsOpen = false;
            rebindWaitingKey = -1;
            rebindWaitingPad = -1;
        }
    }
    else if (overWarpHeader)
    {
        warpOpen = not warpOpen;
        if (warpOpen)
        {
            warpScrollOffset = 0;
            open = false;
            settingsOpen = false;
            rebindWaitingKey = -1;
            rebindWaitingPad = -1;
        }
    }
    else if (settingsOpen and settingsHoverRow == settingsRowFullscreen)
    {
        // FULLSCREEN toggle - mutually exclusive with BORDERLESS (both cover
        // the whole screen, just through different APIs; see
        // scrApplyBorderless's own comment). Only re-run scrApplyBorderless()
        // when turning fullscreen OFF, to restore the normal windowed size -
        // calling it while turning fullscreen ON manually resized/
        // repositioned a window GameMaker had just put into real exclusive
        // fullscreen, stacking a stray extra zoom on top of its own native
        // fullscreen scaling.
        global.fullscreen = not global.fullscreen;
        if (global.fullscreen) global.borderless = false;
        window_set_fullscreen(global.fullscreen);
        if (global.fullscreen)
        {
            // debug: WINDOW SIZE should only ever affect windowed mode, not
            // fullscreen - but scrApplyScreenScale() leaves whatever it last
            // set (e.g. 640x480 at 2X) sitting on the view/port, and
            // entering fullscreen doesn't clear that on its own. GameMaker's
            // native fullscreen scaling then stretches THAT leftover size to
            // fill the display instead of a clean 320x240, compounding into
            // a double zoom - confirmed: WINDOW SIZE 1X->FULLSCREEN looked
            // right, 2X->FULLSCREEN looked doubly zoomed, for exactly this
            // reason. Resetting to a clean 320x240 base here first means
            // fullscreen always looks the same regardless of whatever
            // WINDOW SIZE was set to beforehand.
            //
            // debug: ALSO keeps every OTHER room's own stored camera config
            // in sync, not just the currently active one - level rooms
            // rebuild their camera from scratch from their OWN stored
            // room_set_view config every time they're re-entered (every
            // level attempt), discarding a live-only view/port change the
            // moment a new level loads (confirmed - see
            // scrApplyRoomViews's own comment for the full story)
            scrApplyRoomViews(320, 240);

            if (view_enabled)
            {
                // debug: view_set_wview()/view_set_hview() aren't real
                // functions in this project's GameMaker version - view size
                // is a camera property here, set through __view_set (see
                // __view_set_internal.gml), not a direct view_set_* call
                // like wport/hport are
                __view_set(e__VW.WView, 0, 320);
                __view_set(e__VW.HView, 0, 240);
                view_set_wport(0, 320);
                view_set_hport(0, 240);
            }
        }
        else
        {
            scrApplyBorderless();
        }
        scrSaveSettingsCfg();
    }
    else if (settingsOpen and settingsHoverRow == settingsRowBorderless)
    {
        // BORDERLESS FULLSCREEN toggle - its own "fullscreen windowed" mode
        // (see scrApplyBorderless), not just hiding the title bar on the
        // small screenScale-sized window, which barely looked different.
        // Always fills the whole display - WINDOW SIZE has no effect on it
        // (see the matching guard in scrApplyScreenScale)
        global.borderless = not global.borderless;
        if (global.borderless and global.fullscreen)
        {
            // debug: only actually call window_set_fullscreen(false) when
            // fullscreen was truly on - calling it unconditionally (even
            // when fullscreen was already off) risked a deferred/next-frame
            // window-geometry reset from GameMaker's own fullscreen-exit
            // handling stomping on the resize scrApplyBorderless() just did,
            // leaving the window stuck small instead of filling the display
            global.fullscreen = false;
            window_set_fullscreen(false);
        }
        scrApplyBorderless();
        scrSaveSettingsCfg();
    }
    else if (settingsOpen and settingsHoverRow == settingsRowScale)
    {
        // WINDOW SIZE - 1X/2X/3X/4X, same left/right split as the volume
        // rows. Only meaningful in windowed mode, but harmless to change
        // while fullscreen - it applies next time fullscreen is turned off.
        global.screenScale = clamp(global.screenScale + (mx < settingsMenuX + settingsItemW/2 ? -1 : 1), 1, 4);
        scrApplyScreenScale();
        scrSaveSettingsCfg();
    }
    else if (settingsOpen and settingsHoverRow == settingsRowMusicVol)
    {
        // MUSIC VOL - left half of the row decreases, right half increases.
        // scrApplySoundVolumes() actually re-applies it to the loaded sound
        // assets live - just saving the number (scrSaveSettingsCfg) never
        // did anything until the next launch re-read it in scrInit()
        global.musicVol = clamp(global.musicVol + (mx < settingsMenuX + settingsItemW/2 ? -1 : 1), 0, 17);
        scrApplySoundVolumes();
        scrSaveSettingsCfg();
    }
    else if (settingsOpen and settingsHoverRow == settingsRowSoundVol)
    {
        // SOUND VOL - same left/right split as MUSIC VOL
        global.soundVol = clamp(global.soundVol + (mx < settingsMenuX + settingsItemW/2 ? -1 : 1), 0, 17);
        scrApplySoundVolumes();
        scrSaveSettingsCfg();
    }
    else if (settingsOpen and settingsHoverKeyboardBtn)
    {
        keyboardOpen = not keyboardOpen;
        gamepadOpen = false;
        settingsScrollOffset = 0;
        rebindWaitingKey = -1;
        rebindWaitingPad = -1;
    }
    else if (settingsOpen and settingsHoverGamepadBtn)
    {
        gamepadOpen = not gamepadOpen;
        keyboardOpen = false;
        settingsScrollOffset = 0;
        rebindWaitingKey = -1;
        rebindWaitingPad = -1;
    }
    else if (settingsOpen and keyboardOpen and settingsHoverListRow > -1)
    {
        // key rebind row - the actual capture happens in KeyPress_1 (Any
        // Key), since that's the only event that reliably tells us which
        // key was just pressed; clicking a different row while already
        // waiting just retargets it
        rebindWaitingPad = -1;
        rebindWaitingKey = settingsHoverListRow;
    }
    else if (settingsOpen and gamepadOpen and settingsHoverListRow > -1)
    {
        // gamepad rebind row - captured in Step via scrCheckAnyGamepadButton(),
        // since there's no "any gamepad button" event to hook like KeyPress_1
        rebindWaitingKey = -1;
        rebindWaitingPad = settingsHoverListRow;
    }
    else if (open and hoverRemove > -1)
    {
        scrDebugRemoveItem(hoverRemove);
        // debug: removing an item but leaving it locked just gets it handed
        // right back on the next respawn - the X should mean "get rid of
        // this", not "temporarily take this away"
        locked[hoverRemove] = false;
    }
    else if (open and hoverLock > -1)
    {
        locked[hoverLock] = not locked[hoverLock];
        if (locked[hoverLock])
        {
            // debug: only unlocked->locked should grant the item - the
            // reverse click (locked->unlocked) just drops the lock, it
            // shouldn't hand you the item on the way out
            scrDebugGiveItem(hoverLock);

            // Jetpack (0) and Cape (1) are both back-slot items - only one
            // can be worn at a time, so locking one unlocks the other
            if (hoverLock == 0) locked[1] = false;
            else if (hoverLock == 1) locked[0] = false;

            // held weapons (kind 1) are also mutually exclusive - only one
            // can be held at a time
            if (catalog[hoverLock][3] == 1)
            {
                for (var k = 0; k < array_length(catalog); k += 1)
                {
                    if (k != hoverLock and catalog[k][3] == 1) locked[k] = false;
                }
            }
        }
    }
    else if (open and hoverIndex > -1)
    {
        scrDebugGiveItem(hoverIndex);
        open = false;
    }
    else if (warpOpen and warpHoverLock == 0)
    {
        global.debugSeedLocked = not global.debugSeedLocked;
    }
    else if (warpOpen and warpHoverLock > 0)
    {
        // debug: just pin/unpin the respawn level - no longer also warps you
        // there, click the row itself (not the lock) to actually teleport
        var lvl = warpCatalog[warpHoverLock - 1][1];
        global.debugLockedLevel = (global.debugLockedLevel == lvl) ? 0 : lvl;
    }
    else if (warpOpen and warpHoverIndex == 0)
    {
        seedEditing = true;
        // debug: start blank instead of pre-filling "0" - otherwise typing
        // "123" over the default produced "0123" instead of "123"
        seedEditText = (global.debugSeed == 0) ? "" : string(global.debugSeed);
        keyboard_string = "";
    }
    else if (warpOpen and warpHoverIndex > 0)
    {
        scrDebugWarpToLevel(warpCatalog[warpHoverIndex - 1][1]);
        warpOpen = false;
    }
    else if (open)
    {
        open = false;
    }
    else if (warpOpen)
    {
        warpOpen = false;
    }
    else if (settingsOpen)
    {
        settingsOpen = false;
        rebindWaitingKey = -1;
        rebindWaitingPad = -1;
    }
}

// debug: poll for a gamepad rebind capture - no "any gamepad button" event
// exists to hook the way KeyPress_1 hooks keyboard, so this has to happen
// here every frame while a gamepad rebind row is selected
if (rebindWaitingPad > -1)
{
    var _padBtn = scrCheckAnyGamepadButton();
    if (keyboard_check_pressed(vk_escape))
    {
        rebindWaitingPad = -1;
    }
    else if (_padBtn > -1)
    {
        variable_global_set(joyCatalog[rebindWaitingPad][1], _padBtn);
        rebindWaitingPad = -1;
        scrSaveGamepadCfg();
    }
}

if (mouse_check_button_pressed(mb_right) and instance_exists(oPlayer1) and not oPlayer1.dead)
{
    // mouse_x/mouse_y don't line up with the GUI-space crosshair's own mapping
    // (off by roughly 2x), so compute the room-space target from the GUI mouse
    // position through the view rectangle ourselves instead
    var _vx = __view_get(e__VW.XView, 0);
    var _vy = __view_get(e__VW.YView, 0);
    var _vw = __view_get(e__VW.WView, 0);
    var _vh = __view_get(e__VW.HView, 0);
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _targetX = _vx + (mx / _gw) * _vw;
    var _targetY = _vy + (my / _gh) * _vh;

    // warping straight into solid ground triggers an instant "crushed" death,
    // so only warp when the destination is actually clear
    with (oPlayer1)
    {
        if (place_free(_targetX, _targetY))
        {
            x = _targetX;
            y = _targetY;
            hspeed = 0;
            vspeed = 0;
            grav = 0;
        }
    }
}
