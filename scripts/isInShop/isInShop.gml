function isInShop(argument0, argument1) {
	//
	// isInShop(x, y)
	//
	// Is this point (x, y) in a shop?
	//

	tx = argument0;
	ty = argument1;

	// debug: border solids placed just below the mapped 4x4 room grid (e.g.
	// y >= 528) resolve to room-row 4, which global.roomPath was never
	// assigned for and throws an out-of-range index - any point outside the
	// mapped grid can't be inside a shop room anyway, so just say no
	var rx = scrGetRoomX(tx);
	var ry = scrGetRoomY(ty);
	if (rx < 0 or rx > 3 or ry < 0 or ry > 3) return false;

	if (global.roomPath[rx, ry] == 4 or global.roomPath[rx, ry] == 5)
	    return true;

	return false;


}
