function scrSaveStateApplyInstance(_target, _snapshot) {
	//
	// scrSaveStateApplyInstance(_target, _snapshot)
	//
	// LOAD STATE - blasts a scrSaveStateCaptureInstance() snapshot struct
	// onto _target (an existing instance - either freshly instance_create()d
	// to stand in for something destroy-and-recreated, or Olmec's own
	// still-alive instance being restored in place). Shared so both restore
	// paths in scrLoadState() apply a snapshot identically.
	//
	_target.x = _snapshot.x;
	_target.y = _snapshot.y;
	_target.sprite_index = _snapshot.sprite_index;
	_target.image_index = _snapshot.image_index;
	_target.image_blend = _snapshot.image_blend;
	_target.image_xscale = _snapshot.image_xscale;
	_target.image_yscale = _snapshot.image_yscale;
	_target.direction = _snapshot.direction;
	_target.visible = _snapshot.visible;
	_target.solid = _snapshot.solid;
	_target.depth = _snapshot.depth;

	var _names = variable_struct_get_names(_snapshot.vars);
	for (var i = 0; i < array_length(_names); i++)
	{
	    variable_instance_set(_target, _names[i], variable_struct_get(_snapshot.vars, _names[i]));
	}
	for (var a = 0; a < 12; a++) _target.alarm[a] = _snapshot.alarms[a];
}
