function scrDebugGiveItem(index) {
	// debug: spawn the chosen catalog item on the player, using the same
	// mechanism as the real pickup flow (scrStealItem for equip/consumable
	// items, direct holdItem assignment for held weapons - see KeyPress_117-120
	// on oPlayer1 for the originals this mirrors)

	if (not instance_exists(oPlayer1)) return;

	var entry = oDebugItemMenu.catalog[index];
	var obj = entry[1];
	var kind = entry[3];

	with (oPlayer1)
	{
	    if (kind == 0)
	    {
	        // debug: scrStealItem() always zeroes holdItem out when it's done
	        // with it - real pickup flow never hits this with a weapon
	        // already in hand (you need an empty hand to grab a passive item
	        // to begin with), but this debug path skips that check, so a
	        // currently-held weapon would otherwise get silently orphaned
	        // every time any passive item is (re)given. Stash and restore it
	        // around the steal so passive items never touch what's held
	        var _savedHeld = holdItem;
	        holdItem = instance_create(x, y, obj);
	        holdItem.cost = 0;
	        scrStealItem();
	        holdItem = _savedHeld;
	    }
	    else
	    {
	        if (holdItem != 0) scrDropItem(0, 0);
	        holdItem = instance_create(x, y, obj);
	        holdItem.cost = 0;
	        holdItem.forSale = false;
	        holdItem.held = true;
	        holdItem.isNew = false;
	        pickupItemType = holdItem.type;
	        whoaTimer = whoaTimerMax;
	    }
	}
}
