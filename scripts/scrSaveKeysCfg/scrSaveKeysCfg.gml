function scrSaveKeysCfg() {
	//
	// scrSaveKeysCfg()
	//
	// Write keys.cfg in the same format scrInit() reads back - same 12
	// values, same order, that oKeyConfig/Other_5.gml (the orphaned vanilla
	// rebind room) used to write on room exit. Called immediately whenever
	// the in-menu SETTINGS panel rebinds a key, instead of only on a
	// dedicated confirm/room-exit step.
	//

	var file = file_text_open_write("keys.cfg");
	file_text_write_string(file, string(global.keyUpVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyDownVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyLeftVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyRightVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyJumpVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyAttackVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyItemVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyRunVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyBombVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyRopeVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyFlareVal));
	file_text_writeln(file);
	file_text_write_string(file, string(global.keyPayVal));
	file_text_close(file);
}
