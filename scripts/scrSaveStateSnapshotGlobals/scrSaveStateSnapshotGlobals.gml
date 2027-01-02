function scrSaveStateSnapshotGlobals() {
	//
	// scrSaveStateSnapshotGlobals()
	//
	// SAVE STATE - returns a snapshot struct of every global variable (same
	// reflection technique as scrSaveStateCaptureInstance, just run against
	// the `global` pseudo-instance instead of a regular one), for LOAD
	// STATE's cross-level warp (scrLoadStateCrossLevel()) to reapply before
	// regenerating a saved level.
	//
	// Procedural generation here turns out to branch on a surprising amount
	// of long-lived run state beyond just the RNG seed - global.lake (a
	// coin flip made OUTSIDE the seeded stream, back at the PREVIOUS
	// level's own transition), global.hadDarkLevel (gates a rand() call
	// INSIDE the seeded stream, so a different current value here shifts
	// every draw after it out of sync with the original), global.
	// blackMarket/cityOfGold, and almost certainly others not worth
	// chasing down one at a time - missing even one reliably desyncs the
	// regenerated level from the original despite using the exact right
	// seed (confirmed by this feature's own bug report: items/enemies
	// visibly falling because the terrain under their restored coordinates
	// wasn't actually the same terrain anymore). Snapshotting everything
	// sidesteps having to enumerate, and keep re-enumerating, every such
	// flag by hand.
	//
	// Excludes SAVE STATE's own "ss"-prefixed globals - capturing
	// global.ssGlobals from inside itself would nest the previous snapshot
	// inside every new one, growing without bound over repeated SAVE STATE
	// presses.
	//
	var _names = variable_instance_get_names(global);
	var _data = {};
	for (var i = 0; i < array_length(_names); i++)
	{
	    var _name = _names[i];
	    if (string_copy(_name, 1, 2) == "ss") continue;
	    // debug: GameMaker's own internal/reflection bookkeeping names
	    // (e.g. "@@This@@") show up in variable_instance_get_names() too -
	    // illegal to use as a struct key or pass to variable_instance_set,
	    // crashes outright if not skipped
	    if (string_copy(_name, 1, 2) == "@@") continue;
	    variable_struct_set(_data, _name, variable_instance_get(global, _name));
	}
	return _data;
}
