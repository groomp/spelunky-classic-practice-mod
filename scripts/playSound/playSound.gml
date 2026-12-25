function playSound(argument0) {
	// debug: muting through soundson (see scrSkipOlmecIntroNatural()) relies
	// on audio_master_gain's own fade-to-silence, which doesn't necessarily
	// finish before the compressed, room_speed-accelerated stomp sequence
	// already plays its sounds - letting them bleed through audibly even
	// while "muted". Stopping the sound from ever starting here instead is
	// immune to that ramp-time gap
	if (global.olmecFixHidden) return;

	SS_PlaySound(argument0);


}
