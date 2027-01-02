function SS_LoopMusic(argument0) {
	//sound_loop(argument0)
	// debug: SAVE STATE/LOAD STATE music restore (playMusic.gml) needs the
	// actual playback instance id to query/set its track position later -
	// this used to be discarded entirely
	return audio_play_sound(argument0, 100, true);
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
