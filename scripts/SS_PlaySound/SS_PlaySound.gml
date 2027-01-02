function SS_PlaySound(argument0) {

	// debug: GAME SPEED mod (global.gameSpeedMult) - pitch this one-shot SFX
	// to match, same reasoning as scrApplyMusicPitch uses for music. Music
	// sets pitch on a small fixed list of ASSETS (global.musTitle etc.), so
	// it stays live across a GAME SPEED change even mid-track; SFX route
	// through here from 150+ call sites across the whole project instead,
	// with no such fixed list, so the pitch is set once per PLAYBACK
	// INSTANCE right as it starts - fine for one-shots, which finish well
	// before GAME SPEED is likely to change again
	var _inst = audio_play_sound(argument0,2,0);
	if (_inst != -1) audio_sound_pitch(_inst, global.gameSpeedMult);
	//sound_play(argument0)

	//return false;
	//Play a sound (once)

	/*
	argument0: sound handle as returned by SS_LoadSound
	*/

	/*
	return: nothing
	*/

	//if is_real(argument0) then return "0"
	//return external_call(global.dll_SS_PlaySound,argument0);


}
