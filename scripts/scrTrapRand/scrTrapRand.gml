function scrTrapRand(n) {
	//
	// scrTrapRand(n)
	//
	// Same idea as scrEnemyRand(), but for TRAP spawn rolls (arrow/spear/
	// smash/spring traps in scrEntityGen.gml) - traps get their own,
	// separate hard-mode multiplier instead of sharing enemies' one
	//
	var _n = global.hardMode ? max(1, round(n / 8)) : n;
	return rand(1, _n);
}
