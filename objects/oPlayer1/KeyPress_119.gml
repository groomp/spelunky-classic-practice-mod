// debug: give Mattock, auto-equipped (F8)
if (holdItem != 0) scrDropItem(0, 0);
holdItem = instance_create(x, y, oMattock);
holdItem.cost = 0;
holdItem.forSale = false;
holdItem.held = true;
holdItem.isNew = false;
pickupItemType = holdItem.type;
whoaTimer = whoaTimerMax;
