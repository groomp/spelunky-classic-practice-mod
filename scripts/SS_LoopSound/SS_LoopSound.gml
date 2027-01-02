function SS_LoopSound(argument0) {
	//sound_loop(argument0)
	// debug: GAME SPEED mod (global.gameSpeedMult) - see SS_PlaySound's own
	// comment. Unlike that one, this pitches a LOOPING instance - correct
	// for whatever GAME SPEED is set to the moment this loop starts, but
	// (unlike music, which re-pitches its fixed asset list live on every
	// GAME SPEED change) won't retroactively re-pitch a loop that's
	// already playing through a later change - no list of currently-
	// looping instances is tracked anywhere to revisit. Acceptable gap:
	// ambient loops like this restart often enough (room changes etc.)
	// that this rarely matters in practice
	var _inst = audio_play_sound(argument0,1,1);
	if (_inst != -1) audio_sound_pitch(_inst, global.gameSpeedMult);

	//return false;
	//Start looping a sound. It will play until you stop it.

	/*
	argument0: sound handle as returned by SS_LoadSound
	*/

	/*
	return: nothing
	*/

	//if is_real(argument0) then return "0"
	//return external_call(global.dll_SS_LoopSound,argument0);


}
