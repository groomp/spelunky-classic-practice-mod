function scrApplySoundVolumes() {
	//
	// scrApplySoundVolumes()
	//
	// Pushes global.musicVol/global.soundVol out to every music/sound asset's
	// actual volume via SS_SetSoundVol (which is really just GameMaker's own
	// sound_volume() underneath - see its own source). Factored out of
	// scrInit() (which only ran this once, at startup) so the SETTINGS
	// panel's MUSIC VOL/SOUND VOL rows (oDebugItemMenu/Step_0.gml) can call
	// it too - without this, changing those in-game updated global.musicVol/
	// soundVol and saved them to settings.cfg, but never actually re-applied
	// them to a sound already loaded, so they silently did nothing until the
	// next launch.
	//
	SS_SetSoundVol(global.musTitle, 2000 + 8000 * (global.musicVol/18));
	SS_SetSoundVol(global.musCave, 2000 + 8000 * (global.musicVol/18));
	SS_SetSoundVol(global.musLush, 2000 + 8000 * (global.musicVol/18));
	SS_SetSoundVol(global.musIce, 2000 + 8000 * (global.musicVol/18));
	SS_SetSoundVol(global.musTemple, 2000 + 8000 * (global.musicVol/18));
	SS_SetSoundVol(global.musBoss, 2000 + 8000 * (global.musicVol/18));
	SS_SetSoundVol(global.musVictory, 2000 + 8000 * (global.musicVol/18));
	SS_SetSoundVol(global.musCredits, 2000 + 8000 * (global.musicVol/18));

	SS_SetSoundVol(global.sndIgnite, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndTeleport, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndJetpack, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndWhip, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndJump, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndThrow, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndClimb1, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndClimb2, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndShotgun, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndBowPull, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndSteps, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndBlink1, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndBlink2, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndHit, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndHurt, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndDie, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndCoin, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndGem, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndPickup, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndChestOpen, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndPush, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndMattockBreak, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndTrap, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndClick, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndBreak, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndThud, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndThump, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndCrunch, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndSplash, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndFlame, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndExplosion, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndBoing, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndArrowTrap, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndDamsel, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndKiss, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndGhost, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndBat, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndGiantSpider, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndSpiderJump, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndFrog, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndZombie, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndMonkey, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndAlert, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndCavemanDie, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndAlien, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndLaser, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndLaserCharge, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndSmallExplode, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndPsychic, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndYetiYell, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndBigJump, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndSlam, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndPFall, 2000 + 8000 * (global.soundVol/18));
	SS_SetSoundVol(global.sndTFall, 2000 + 8000 * (global.soundVol/18));
}
