function scrTrackDestroyedTerrain() {
	//
	// scrTrackDestroyedTerrain()
	//
	// SAVE STATE/LOAD STATE - call on `self` (a destructible wall/floor
	// tile - oBlock/oTemple/oBrick/oLush/oIce) right before destroying it
	// from a GAMEPLAY cause (a bomb blast, a mattock dig - see
	// oExplosion/Collision_oSolid.gml and oMattockHit/Other_7.gml for the
	// two call sites), so LOAD STATE can put it back exactly as it was at
	// the saved moment.
	//
	// Deliberately NOT called from this object's own Destroy event - that
	// also fires during ordinary room teardown (leaving the level/room_goto
	// destroys every non-persistent instance, tile included), which would
	// wrongly log every wall in the room as "destroyed" on every level
	// transition. Calling this only from the specific gameplay actions that
	// actually destroy terrain avoids that.
	//
	// Only object_index/x/y/sprite_index/image_index - enough to faithfully
	// recreate a plain destructible tile via instance_create(), not a full
	// instance serialization (that's what scrSaveStateCaptureInstance() is
	// for - enemies/items/treasure/pushable blocks, not hundreds of static
	// tiles).
	//
	if (not global.ssValid or invincible) return;

	array_push(global.ssDestroyedTerrain, {
	    obj: object_index,
	    x: x,
	    y: y,
	    spr: sprite_index,
	    img: image_index
	});
}
