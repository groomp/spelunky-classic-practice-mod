// debug: captures the next key press for the SETTINGS panel's rebind rows.
// Any Key is the only event that reliably reports which key was just
// pressed - Step can't tell except by scanning every vk code every frame.
// rebindWaitingKey >= 0 is an index into keyCatalog (GAME SETTINGS). -2/-3/-4
// are special-cased sentinels for the save/load state (MOD SETTINGS) and
// hide UI (GAME SETTINGS) hotkeys (keySaveStateVal/keyLoadStateVal/
// keyHideUIVal) - those aren't in keyCatalog since they persist through
// scrSaveSettingsCfg(), not scrSaveKeysCfg(). Sentinel handling here
// doesn't care which panel set rebindWaitingKey, just that one of the two
// is still open (see the guard just below)
//
// debug: this instance stays active during normal unpaused gameplay too
// (see oScreen/Step_1.gml's own comment), so if rebindWaitingKey were ever
// left stuck by some path that closes the settings panel without resetting
// it, the very next ordinary key the player presses - a movement/action
// key, pressed constantly - would get silently captured as a new hotkey
// binding. Requiring the panel to still actually be open is a safety net
// against that whole class of bug, not just the one path that caused it
if (not (gameSettingsOpen or modSettingsOpen))
{
    rebindWaitingKey = -1;
}
else if (rebindWaitingKey > -1)
{
    if (keyboard_key == vk_escape)
    {
        // ESC TO KEEP SAME, same convention oKeyConfig used
        rebindWaitingKey = -1;
    }
    else
    {
        variable_global_set(keyCatalog[rebindWaitingKey][1], keyboard_key);
        rebindWaitingKey = -1;
        scrSaveKeysCfg();
    }
}
else if (rebindWaitingKey == -2 or rebindWaitingKey == -3 or rebindWaitingKey == -4)
{
    if (keyboard_key != vk_escape)
    {
        if (rebindWaitingKey == -2) global.keySaveStateVal = keyboard_key;
        else if (rebindWaitingKey == -3) global.keyLoadStateVal = keyboard_key;
        else global.keyHideUIVal = keyboard_key;
        scrSaveSettingsCfg();
    }
    rebindWaitingKey = -1;
}
