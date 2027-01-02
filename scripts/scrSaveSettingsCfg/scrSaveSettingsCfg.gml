function scrSaveSettingsCfg() {
	//
	// scrSaveSettingsCfg()
	//
	// Write settings.cfg in the same format scrInit() reads back. Nothing in
	// this project ever wrote this file before. graphicsHigh/downToRun/
	// gamepadOn aren't exposed by any menu yet, so just persist whatever
	// they currently are instead of a hardcoded default, in case something
	// else sets them later.
	//

	var file = file_text_open_write("settings.cfg");
	file_text_write_string(file, global.fullscreen ? "1" : "0");
	file_text_writeln(file);
	file_text_write_string(file, global.graphicsHigh ? "1" : "0");
	file_text_writeln(file);
	file_text_write_string(file, global.downToRun ? "1" : "0");
	file_text_writeln(file);
	file_text_write_string(file, global.gamepadOn ? "1" : "0");
	file_text_writeln(file);
	file_text_write_string(file, string(global.screenScale));
	file_text_writeln(file);
	file_text_write_string(file, string(global.musicVol));
	file_text_writeln(file);
	file_text_write_string(file, string(global.soundVol));
	file_text_writeln(file);
	file_text_write_string(file, global.borderless ? "1" : "0");
	file_text_writeln(file);
	// debug: infiniteMattock/godMode/allowDownTeleport/gameSpeedMult/
	// hardMode are intentionally NOT written here any more - see scrInit()'s
	// own comment on why those reset to OFF every launch instead of persisting
	file_text_write_string(file, string(global.keySaveStateVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyLoadStateVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyHideUIVal));
	file_text_close(file);
}
