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

var overHeader = (mx >= menuX and mx <= menuX + (open ? itemW : itemHeaderW) and my >= menuY and my <= menuY + headerH);
hoverHeader = overHeader;

var n = array_length(catalog);
var maxScroll = max(0, n - visibleRows);
var shown = min(n, visibleRows);

// WARP header sits directly under whatever the ITEMS section is currently showing
warpMenuY = menuY + headerH + (open ? shown*itemH : 0) + 4;
var overWarpHeader = (mx >= menuX and mx <= menuX + (warpOpen ? warpItemW : warpHeaderW) and my >= warpMenuY and my <= warpMenuY + headerH);
hoverWarpHeader = overWarpHeader;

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
if (open)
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
if (warpOpen)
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
        }
    }
    else if (overWarpHeader)
    {
        warpOpen = not warpOpen;
        if (warpOpen)
        {
            warpScrollOffset = 0;
            open = false;
        }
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
