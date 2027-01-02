function scrEnemyRand(n) {
	//
	// scrEnemyRand(n)
	//
	// Drop-in replacement for rand(1,n) at the specific rolls that decide
	// whether an ENEMY (or a special LEVEL variant - Cemetery/Sac Pit/Snake
	// Pit/Alien/Lake) spawns/triggers. HARD MODE (global.hardMode) divides
	// the denominator by a flat multiplier - a straight probability bump
	// rather than spawning duplicates, since each roll only ever has one
	// shot per candidate tile anyway. Traps have their OWN multiplier/
	// function - see scrTrapRand() - and Yeti Lair/Dark Level are hardcoded
	// to their own explicit hard-mode odds instead of using this at all
	//
	var _n = global.hardMode ? max(1, round(n / 15)) : n;
	// debug: RANDOMIZER mod (global.modRandomizer) - doubles spawn rate
	// (half the denominator = double the probability of this particular
	// roll hitting), stacking with HARD MODE's own divisor above if both
	// are on at once
	if (global.modRandomizer) _n = max(1, round(_n / 2));
	return rand(1, _n);
}
