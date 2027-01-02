function sound_play(argument0) {
	// ------------------------------------------------------------
	/// @description Plays the indicated sound once.
	/// @param index The index of the sound to play

	// debug: GAME SPEED mod (global.gameSpeedMult) - see SS_PlaySound's own
	// comment, same one-shot-instance pitching, just through this legacy
	// wrapper instead (used by oTemp's arrow trap sound)
	var _inst = audio_play_sound( argument0, 10, false );
	if (_inst != -1) audio_sound_pitch(_inst, global.gameSpeedMult);



}
