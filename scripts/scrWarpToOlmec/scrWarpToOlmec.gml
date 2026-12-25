function scrWarpToOlmec() {
	// debug: warp straight to Olmec, skipping the intro cutscene
	stopAllMusic();
	global.tofu = true;
	global.gameStart = true;
	global.currLevel = 16;
	global.cityOfGold = false;
	global.skipOlmecIntro = true;
	// restore health - otherwise a fresh oPlayer1 spawning with the 0 health
	// left over from the death that triggered this warp dies again instantly,
	// re-triggering the instant-restart hook in oGame/Step_0.gml (infinite loop)
	global.plife = 4;
	global.drawHUD = true;
	// debug: see scrDebugWarpToLevel.gml - a fast title-screen warp can beat
	// oTitle's startup alarm chain to flipping canPause back on
	if (instance_exists(oScreen)) oScreen.canPause = true;
	room_goto(rOlmec);
}
