if (instance_exists(oScreen))
{
    oScreen.enabled = true;
    // debug: oScreen.hudFallbackActive only gets cleared by oScreen's own
    // room-change check, which compares the GameMaker room resource id - but
    // every normal level reuses the same rLevel room resource (regenerated
    // in place), so warping from one level to another never actually
    // changes that value, and the flag (set true by a pause earlier) stays
    // stuck on. oLevel is room-placed fresh in every level regardless of
    // resource reuse, so clear it here instead for a reliable per-level reset.
    oScreen.hudFallbackActive = false;
}
global.drawHUD = true;
global.gameStart = true;
global.shake = 0;
shakeSwitch = false;
musicFade = false;
musicFadeTimer = 0;
global.xviewPrev = 0
global.yviewPrev = 0;

// debug: the camera's object-follow target for this room was bound via
// room_set_view() back at GAME START (scrApplyRoomViews(), called once from
// oScreen/Create_0.gml), before any oPlayer1 instance existed yet - per
// GameMaker's own docs, if no instance of the followed object exists at the
// moment the target is set, the view just never moves, ever, even once a
// real instance shows up later (confirmed - this is why the camera looked
// permanently stuck at level start regardless of screenScale/view size).
// oLevel's own Step event (below) rebinds the follow target to the actual
// LIVE oPlayer1 instance once this level has one
levelCameraInit = false;

global.xmoney = 0;
global.xtime = 0;

global.ghostExists = false;

if (global.darkLevel) darkness = 1;
else darkness = 0;
global.darknessLerp = 0;

if (global.music)
{
    startMusic();
}

if (instance_exists(oPlayer1))
{
    with oPlayer1
    {
        scrHoldItem(global.pickupItem);
        // safe check instead of just setting holditem
        if (instance_exists(holdItem)) {
            holdItem.cost = 0;
            }
        if (global.kaliPunish >= 2)
        {
            instance_create(x, y, oBall);
            obj = instance_create(x, y, oChain);
            obj.linkVal = 1;
            obj = instance_create(x, y, oChain);
            obj.linkVal = 2;
            obj = instance_create(x, y, oChain);
            obj.linkVal = 3;
            obj = instance_create(x, y, oChain);
            obj.linkVal = 4;
        }
    }
}

