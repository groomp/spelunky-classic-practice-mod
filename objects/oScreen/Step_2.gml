// this sets surface 'screen' as the drawing target for everything in the game, so all drawing will be done on this surface and not on the game screen
//surface_set_target(screen);

// debug: SAVE STATE/LOAD STATE global hotkeys (default F8/F9, rebindable in
// MOD SETTINGS next to the SAVE STATE/LOAD STATE rows) - lets you
// quicksave/quickload during live gameplay without opening the pause menu.
// Gated on not paused since the menu's own click rows already cover the
// paused case, and this avoids colliding with oDebugItemMenu's rebind
// capture (KeyPress_1.gml), which also only runs while paused
// debug: TEMP DIAGNOSTIC - logging exactly which gate condition is false
// whenever the bound key is actually pressed but the hotkey doesn't fire,
// to track down the "won't work right after respawn, until I pause once"
// report. Remove once that's confirmed fixed.
if (global.keySaveStateVal != 0 and keyboard_check_pressed(global.keySaveStateVal))
{
    if (not paused and instance_exists(oPlayer1) and not oPlayer1.dead) scrSaveState();
    else show_debug_message("TEMPDEBUG SAVE STATE blocked - paused=" + string(paused) + " playerExists=" + string(instance_exists(oPlayer1)) + " dead=" + string(instance_exists(oPlayer1) ? oPlayer1.dead : -1));
}
if (global.keyLoadStateVal != 0 and keyboard_check_pressed(global.keyLoadStateVal))
{
    if (not paused and instance_exists(oPlayer1) and not oPlayer1.dead) scrLoadState();
    else show_debug_message("TEMPDEBUG LOAD STATE blocked - paused=" + string(paused) + " playerExists=" + string(instance_exists(oPlayer1)) + " dead=" + string(instance_exists(oPlayer1) ? oPlayer1.dead : -1));
}

