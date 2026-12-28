// GAME SETTINGS - opens/closes from the pause menu instead of a clickable
// gear icon. This used to be a hidden vanilla debug key (quick-kill via
// pause, setting global.plife=-99) that was never shown in the pause menu's
// own text and isn't needed now that the practice mod's warp/restart tools
// cover fast resets - removed per request so this key could be reused here.
//
// debug: F1 again per request. Moved to P earlier this mod's history
// because F1 never seemed to reach the game at all back then (confirmed
// gameSettingsOpen toggled correctly in code, but nothing appeared on
// screen, even after fixing every gating/draw-order bug in that chain) -
// suspected Windows/OEM media-key remapping or GameMaker's own IDE reserving
// F1, never conclusively root-caused. If F1 silently does nothing again
// when tested, that's the same old issue resurfacing, not a new bug here.
//
// debug: split into F1 GAME SETTINGS (this file) / F2 MOD SETTINGS
// (KeyPress_113.gml) per request - mutually exclusive, same as KEYBOARD/
// GAMEPAD already were
if (paused)
{
    with (oDebugItemMenu)
    {
        gameSettingsOpen = not gameSettingsOpen;
        if (gameSettingsOpen)
        {
            settingsScrollOffset = 0;
            open = false;
            warpOpen = false;
            modSettingsOpen = false;
        }
        else
        {
            rebindWaitingKey = -1;
            rebindWaitingPad = -1;
        }
    }
}
