function scrSaveStateCaptureInstance() {
	//
	// scrSaveStateCaptureInstance()
	//
	// SAVE STATE - returns a generic snapshot struct of `self`. Called from
	// inside a `with (oEnemy)`/`with (oItem)`/`with (oTreasure)`/
	// `with (oMoveableSolid)`/`with (oOlmec)` loop in scrSaveState() - one
	// call per tracked instance currently in the room; the caller decides
	// where the returned struct goes (global.ssInstances for destroy-and-
	// recreate families, global.ssOlmec for Olmec's own in-place restore -
	// see scrLoadState's comment on why Olmec isn't destroyed/recreated
	// like the others).
	//
	// Captures every USER-DEFINED instance variable via reflection
	// (variable_instance_get_names - this does NOT return built-ins like x/y/
	// sprite_index, so those are captured separately below), plus alarms
	// (a separate built-in array, not named variables). This is what makes
	// LOAD STATE "actually go back in time" instead of just resetting the
	// player's position - a killed enemy, a picked-up item, a pushed block,
	// or an enemy mid-attack-timer all round-trip through this, not just
	// positions.
	//
	// Known gap: if an instance holds a reference (an id) to ANOTHER instance
	// that's also being destroyed-and-recreated by this same system, that
	// reference goes stale on load (points at the now-destroyed old
	// instance). Not guarded against here - relies on this codebase's
	// existing instance_exists() defensive checks wherever such a reference
	// gets used later. Separately - and this one DOES need guarding against,
	// see scrLoadState() - some Destroy events (e.g. oBomb's, which nulls
	// out a paired enemy's bombID) dot-reference a SECOND instance that this
	// same bulk-teardown sweep may have already destroyed, which crashes
	// outright ("Unable to find any instance for object index ...") rather
	// than failing quietly - that's why the teardown uses
	// instance_destroy(id, false) instead of a plain instance_destroy().
	//
	var _vars = variable_instance_get_names(id);
	var _data = {};
	for (var i = 0; i < array_length(_vars); i++)
	{
	    var _name = _vars[i];
	    // debug: id/object_index identify THIS (about to be destroyed)
	    // instance, not whatever LOAD STATE recreates - meaningless to copy
	    if (_name == "id" or _name == "object_index") continue;
	    // debug: GameMaker's own internal/reflection bookkeeping names
	    // (e.g. "@@This@@") show up in variable_instance_get_names() too -
	    // illegal to use as a struct key or pass to variable_instance_set,
	    // crashes outright if not skipped (confirmed via the global-scope
	    // version of this same capture, scrSaveStateSnapshotGlobals())
	    if (string_copy(_name, 1, 2) == "@@") continue;
	    variable_struct_set(_data, _name, variable_instance_get(id, _name));
	}

	var _alarms = array_create(12);
	for (var i = 0; i < 12; i++) _alarms[i] = alarm[i];

	return {
	    obj: object_index,
	    x: x,
	    y: y,
	    sprite_index: sprite_index,
	    image_index: image_index,
	    image_blend: image_blend,
	    image_xscale: image_xscale,
	    image_yscale: image_yscale,
	    direction: direction,
	    visible: visible,
	    solid: solid,
	    depth: depth,
	    vars: _data,
	    alarms: _alarms
	};
}
