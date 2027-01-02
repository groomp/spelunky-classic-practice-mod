function scrApplyMusicPitch() {
	//
	// scrApplyMusicPitch()
	//
	// Keeps music in sync with the GAME SPEED mod (global.gameSpeedMult) -
	// audio_sound_pitch raises/lowers playback speed AND pitch together
	// (same as a tape/record sped up or slowed down), matching how
	// scrApplyGameSpeed already scales room_speed. Set on each music
	// ASSET (not a specific audio_play_sound instance) so this covers
	// whichever track is currently playing without having to track
	// playMusic's instance ids, and so a track that starts later already
	// has the right pitch instead of waiting for the next GAME SPEED
	// change - see scrApplyGameSpeed and playMusic, the two call sites.
	//
	audio_sound_pitch(global.musTitle, global.gameSpeedMult);
	audio_sound_pitch(global.musCave, global.gameSpeedMult);
	audio_sound_pitch(global.musLush, global.gameSpeedMult);
	audio_sound_pitch(global.musIce, global.gameSpeedMult);
	audio_sound_pitch(global.musTemple, global.gameSpeedMult);
	audio_sound_pitch(global.musBoss, global.gameSpeedMult);
	audio_sound_pitch(global.musVictory, global.gameSpeedMult);
	audio_sound_pitch(global.musCredits, global.gameSpeedMult);
}
