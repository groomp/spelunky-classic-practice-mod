function scrJoyName(code) {
	//
	// scrJoyName(code)
	//
	// Display name for a gp_* button constant, Xbox-style naming (matches
	// the face-button layout most players' controllers map to, same spirit
	// as oKeyConfig's old PS-style button-number comment in oGamepad).
	//

	switch (code)
	{
	    case gp_face1: return "A";
	    case gp_face2: return "B";
	    case gp_face3: return "X";
	    case gp_face4: return "Y";
	    case gp_shoulderl: return "LB";
	    case gp_shoulderr: return "RB";
	    case gp_shoulderlb: return "LT";
	    case gp_shoulderrb: return "RT";
	    case gp_select: return "BACK";
	    case gp_start: return "START";
	    case gp_stickl: return "L STICK";
	    case gp_stickr: return "R STICK";
	}

	return "BTN " + string(code);
}
