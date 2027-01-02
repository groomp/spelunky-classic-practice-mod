function scrApplyGameSpeed() {
	//
	// scrApplyGameSpeed()
	//
	// GAME SPEED mod setting (global.gameSpeedMult, 0.1X-5X) - this project's
	// physics are frame-based, not delta-time scaled (xVel/yVel/timers all
	// advance a fixed amount PER STEP, not per elapsed real second), so
	// changing room_speed (steps simulated per real second) is exactly a
	// speed hack: higher runs the same per-step motion/countdowns faster in
	// real time, lower runs them slower. 30 is this project's normal
	// baseline room_speed (see oOlmec/Alarm_5.gml, the one other place that
	// restores it - that one respects this too, instead of hardcoding 30,
	// so the Olmec fight's own internal fast-forward trick doesn't silently
	// reset GAME SPEED back to normal once it hands control back).
	//
	room_speed = round(30 * global.gameSpeedMult);

	// debug: keep music in lockstep with it - see scrApplyMusicPitch()
	scrApplyMusicPitch();
}
