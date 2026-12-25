function scrDebugRemoveItem(index) {
	// debug: undo the effect of scrDebugGiveItem(index) - clears the matching
	// "has___" flag / worn instance for equip items, decrements consumable
	// counts back down, or drops the currently held weapon if it matches

	if (not instance_exists(oPlayer1)) return;

	var entry = oDebugItemMenu.catalog[index];
	var kind = entry[3];
	var type = entry[4];

	if (kind == 1)
	{
	    with (oPlayer1)
	    {
	        if (holdItem != 0 and holdItem.type == type)
	        {
	            with (holdItem) { instance_destroy(); }
	            holdItem = 0;
	            pickupItemType = "";
	        }
	    }
	    return;
	}

	if (type == "Jetpack") global.hasJetpack = false;
	else if (type == "Cape")
	{
	    global.hasCape = false;
	    with (oCape) { instance_destroy(); }
	}
	else if (type == "Compass") global.hasCompass = false;
	else if (type == "Parachute") global.hasParachute = false;
	else if (type == "Spectacles") global.hasSpectacles = false;
	else if (type == "Gloves") global.hasGloves = false;
	else if (type == "Mitt") global.hasMitt = false;
	else if (type == "Spring Shoes") global.hasSpringShoes = false;
	else if (type == "Spike Shoes") global.hasSpikeShoes = false;
	else if (type == "Jordans") global.hasJordans = false;
	else if (type == "Udjat Eye") global.hasUdjatEye = false;
	else if (type == "Ankh") global.hasAnkh = false;
	else if (type == "Crown") global.hasCrown = false;
	else if (type == "Kapala") global.hasKapala = false;
	else if (type == "Paste") global.hasStickyBombs = false;
	else if (type == "Bomb Bag") global.bombs = max(0, global.bombs - 3);
	else if (type == "Bomb Box") global.bombs = max(0, global.bombs - 12);
	else if (type == "Rope Pile") global.rope = max(0, global.rope - 3);
}
