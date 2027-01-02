with other
{
    // debug: HARD MODE's 3-Olmec fight - oOlmec is itself part of the
    // oSolid family (oOlmec -> oMovingSolid -> oSolid, needed so the
    // player can stand/ride on its back), so this event - meant to carve
    // through a destructible floor/wall tile under the stomp - was ALSO
    // firing whenever one Olmec's slam shockwave touched another Olmec,
    // destroying that other Olmec outright. Real terrain is never an
    // oOlmec, so skip the carve/destroy entirely when it is one
    if (object_index != oOlmec)
    {
        cleanDeath = false;
        tile = tile_layer_find(3, x, y-16);
        if (tile) tile_delete(tile);
        instance_destroy();
    }
}

