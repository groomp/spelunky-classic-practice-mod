tempDebugLoggedEntry3 = false;
_dbgPrevHidden = global.olmecFixHidden;
_dbgPrevSpeed = room_speed;
_dbgPrevActive = -1;

shopWall = false;
makeActive();
setCollisionBounds(2, 0, 62, 64);
xVel = 0
yVel = 0
yDelta = -0.4
myGrav = 0.2;
invincible = true;
viscidTop = 1;
carryPlayer = false;
image_speed = 0.4

LEFT = 0;
RIGHT = 1;
facing = rand(0,1);

// status
CLONEWAIT = -3;
START2 = -2;
START1 = -1;
IDLE = 0
BOUNCE = 1
RECOVER = 2
WALK = 3
DROWNING = 4;
PREPARE = 5;
SLAM = 6;
CREATE = 7;
DEAD = 99;
status = -1;

counter = 0;
bounceCounter = 0
slammed = false;
// debug: time-based cooldown on the isCollisionTop(1) slam-spawn in
// Step_0.gml - see its own comment
topBumpCooldown = 0;

// debug: RANDOMIZER - edge-detect flag for Step_0.gml's "reactivate the 20
// frozen Randomizer-level enemies" check (global.randomizerFrozenEnemies,
// see scrInit.gml/scrInitLevel.gml) - only meaningful for whichever
// instance is global.olmecMainOlmec, but harmless to declare on every
// instance (clones' own id never matches that check anyway)
introEndedHandled = false;

// debug: HARD MODE's 3-Olmec fight - see the clone-spawn block below.
// global.spawningOlmecClones is already true for exactly the duration of
// the two instance_create() calls there, so a clone's OWN Create event
// (running synchronously inside that window) can read it right here to
// know it's being created AS a clone, without needing any new global or
// an argument instance_create() has no way to pass
isOlmecClone = global.spawningOlmecClones;
cloneTargetX = x;
cloneTargetY = y;

// debug: RANDOMIZER mod (global.modRandomizer) - this normally-unconditional
// block locks the camera's followed object onto oOlmec himself (zero
// border, hardcoded YView) for his scripted "emerges from the rock" intro
// reveal, to be handed back to oPlayer1 later by Alarm_5/scrSkipOlmecIntro
// once that intro finishes or gets skipped. The randomizer's enemy-pool
// swap (scrInitLevel.gml) re-runs this same Create on an Olmec DROPPED INTO
// AN ORDINARY LEVEL as a boss-slot replacement, with no intro ever playing
// to hand the camera back - leaving it stuck on Olmec instead of the
// player. Skip the whole lock for THAT case only (not really his own
// level/fight at all) - go straight to his normal idle/bounce loop instead
// (status is IDLE below, not the camera-panning START1/START2 default), no
// camera code runs anywhere in that loop.
//
// debug: per request, this used to trigger on modRandomizer alone,
// regardless of level - meaning the REAL boss fight, warped/played into on
// his own level with Randomizer simply turned on, ALSO skipped the whole
// camera-lock/intro/worship-conversion sequence every time, even though
// there's a real Alarm_5 handoff waiting for it just like normal play.
// Symptoms: camera never focused on him, and the oCavemanWorship/
// oHawkmanWorship statues near him never convert to live enemies
// (Alarm_1/Alarm_6 do that, and never fired) - permanently frozen statues
// instead. Now only the "swapped in elsewhere" case above skips any of
// this - his own real fight runs the normal sequence unconditionally.
//
// debug: checks global.currLevel == 16, not global.levelType == 4 (an
// earlier version of this fix did, and still went to a black screen) -
// global.levelType is only set by scrInitLevel(), called from a DIFFERENT
// instance's (oGame's) Create event, so relying on it here depends on
// oGame's Create having already run before this one within the SAME room -
// a same-room instance-creation-order assumption that's fragile and not
// guaranteed. global.currLevel is set directly by scrWarpToOlmec()/
// scrDebugWarpToLevel()/the normal level-progression code, always BEFORE
// room_goto() fires - no cross-instance ordering dependency at all
show_debug_message("TEMPDEBUG5 oOlmec Create id=" + string(id) + " hardMode=" + string(global.hardMode) + " modRandomizer=" + string(global.modRandomizer) + " isOlmecClone=" + string(isOlmecClone) + " spawningOlmecClones=" + string(global.spawningOlmecClones) + " currLevel=" + string(global.currLevel) + " levelType=" + string(global.levelType) + " x=" + string(x) + " y=" + string(y));

var _isRandomizerElsewhere = global.modRandomizer and global.currLevel != 16;

if (_isRandomizerElsewhere or global.spawningMinionOlmec)
{
    status = IDLE;
    counter = rand(40, 100);
    // debug: the object's own default sprite (sOlmecStart1) is his
    // pre-awake stone look - Alarm_3/scrSkipOlmecIntro both set sOlmec
    // (the awake, yellow look) as the LAST step of the real intro, which
    // never runs here
    sprite_index = sOlmec;

    // debug: RANDOMIZER - a swapped-in-elsewhere Olmec never becomes
    // global.olmecMainOlmec (that only happens in the camera-lock branch
    // below, which this skips entirely) - see scrDebugWarpToLevel.gml's
    // own fix for the black-screen bug this caused. Defensively clear any
    // skip-intro request too, in case one is still pending from dying
    // mid-fight and warping straight back in (scrWarpToOlmec always sets
    // global.skipOlmecIntro) - with no main instance to ever consume it,
    // it would otherwise sit there and wrongly fire on some LATER,
    // non-Randomizer Olmec encounter instead
    if (_isRandomizerElsewhere)
    {
        global.skipOlmecIntro = false;
        global.skipOlmecIntroNatural = false;
    }
}
else if (isOlmecClone)
{
    // debug: HARD MODE's 3-Olmec fight - per request, clones must not be
    // visible/active until the ORIGINAL (non-clone) Olmec's own intro
    // (camera reveal + wake-up Alarms) actually finishes. Previously every
    // clone ran this same START1/START2/Alarm sequence fully independently
    // - each one's own START1 check compares against the SAME shared view
    // value, so the TIMING happened to line up, but every clone sits well
    // outside the tight intro camera's frame the whole time, fully visible
    // in its pre-awake pose while the camera is still busy revealing the
    // one instance it's actually locked onto ("spawning in pre intro
    // animation"). Park invisible and off in the void until the real
    // intro signals done (see CLONEWAIT in Step_0.gml and
    // global.olmecMainOlmec, set below) - also physically out of the way
    // so it can't collide with/jitter against anything while waiting,
    // without needing to gate every unconditional movement/collision
    // check earlier in Step_0.gml for this one status
    visible = false;
    status = CLONEWAIT;
    x = -1000;
    y = -1000;
}
else
{
    __view_set( e__VW.HBorder, 0, 0 );
    __view_set( e__VW.VBorder, 0, 0 );
    __view_set( e__VW.YView, 0, 400 );
    // debug: HARD MODE's 3-Olmec fight - per request, this used to pass
    // the generic oOlmec OBJECT here, not a specific instance. With only
    // one Olmec ever existing (vanilla) that's unambiguous, but now that
    // 2 clones exist too (one of them possibly parked off at
    // (-1000,-1000) in CLONEWAIT - see below), the engine has more than
    // one instance of this object to pick from for its own camera-follow
    // resolution, and picking a parked clone instead of this instance
    // visibly snaps/glitches the camera. Pass this specific instance (id)
    // instead - unambiguous regardless of how many other Olmecs exist
    __view_set( e__VW.Object, 0, id );
    // debug: lets CLONEWAIT clones (above) know when the real intro ends
    global.olmecMainOlmec = id;
}

// debug: HARD MODE - fight 3 Olmecs instead of 1, per request. Cloning from
// whichever instance's Create runs first (room load or scrWarpToOlmec's
// room_goto(rOlmec)) instead of placing 2 extra room instances, so this
// applies everywhere a fresh oOlmec gets created without touching rOlmec's
// layout. global.spawningOlmecClones guards against each clone's own Create
// event recursively spawning 2 more of itself. global.spawningMinionOlmec
// excludes a yellow-ball-spawned minion Olmec (oYellowBall/Step_0.gml) from
// this entirely - it's meant to be one extra enemy, not a second 3-Olmec
// boss fight spawning on top of the real one
if (global.hardMode and not global.spawningOlmecClones and not global.spawningMinionOlmec)
{
    global.spawningOlmecClones = true;
    instance_create(x - 200, y, oOlmec);
    instance_create(x + 200, y, oOlmec);
    global.spawningOlmecClones = false;
}

