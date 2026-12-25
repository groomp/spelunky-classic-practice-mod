function scrFindConnectedGamepadSlot() {
    // debug: scan every gamepad slot for a connected device instead of
    // assuming a fixed slot number - which slot a real controller ends up in
    // depends on the player's own Windows/driver setup (Steam Input, DS4/DS5
    // compatibility layers, etc. can all shift it), so hardcoding one slot
    // works on one machine and silently breaks on another
    var _max = 12;
    for (var _i = 0; _i < _max; _i += 1)
    {
        if (gamepad_is_connected(_i)) return _i;
    }
    return -1;
}
