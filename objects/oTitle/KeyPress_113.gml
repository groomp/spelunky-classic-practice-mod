// debug: F2 is also oScreen's MOD SETTINGS hotkey now (oScreen/
// KeyPress_113.gml) - rTitle is one of the rooms pausing is allowed in, so
// without this guard pressing F2 to open Mod Settings while paused here
// would ALSO immediately warp into the Level Editor underneath it. Only
// fire this one while not paused, same as before otherwise.
if (not oScreen.paused)
{
    stopAllMusic();
    global.testLevel = "";
    room_goto(rLevelEditor);
}

