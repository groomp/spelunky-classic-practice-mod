// MOD SETTINGS - opens/closes from the pause menu, F2 (see KeyPress_112.gml's
// own comment for why F1 is GAME SETTINGS instead of this). Mutually
// exclusive with GAME SETTINGS, same as KEYBOARD/GAMEPAD already were.
if (paused)
{
    with (oDebugItemMenu)
    {
        modSettingsOpen = not modSettingsOpen;
        if (modSettingsOpen)
        {
            settingsScrollOffset = 0;
            open = false;
            warpOpen = false;
            gameSettingsOpen = false;
        }
        else
        {
            rebindWaitingKey = -1;
            rebindWaitingPad = -1;
        }
    }
}
