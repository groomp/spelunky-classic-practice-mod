// debug: the gamepad slot found at startup (__init_joystick) can be wrong if
// the controller wasn't finished enumerating yet, or it can disconnect and
// get reassigned to a different slot on reconnect - keep it current
if (not gamepad_is_connected(global.__jstick_pad1))
{
    var _found = scrFindConnectedGamepadSlot();
    if (_found >= 0) global.__jstick_pad1 = _found;
}

startReleased = false;
startPressed = false;
leftReleased = false;
leftPressed = false;
rightReleased = false;
rightPressed = false;
upReleased = false;
upPressed = false;
downReleased = false;
downPressed = false;
jumpReleased = false;
jumpPressed = false;
attackReleased = false;
attackPressed = false;
itemReleased = false;
itemPressed = false;
bombReleased = false;
bombPressed = false;
ropeReleased = false;
ropePressed = false;
flareReleased = false;
flarePressed = false;
payReleased = false;
payPressed = false;

count += 1;

// debug: every action button used to go through a mix of hardcoded
// gp_face*/gp_shoulderl buttons (jump/attack/item - global.joyJumpVal/
// joyAttackVal/joyItemVal were read/written by scrInit() but never
// actually consulted here) and the legacy joystick_check_button(joyid, ...)
// API with joyid stuck at a hardcoded 0 (run/bomb/rope/flare/pay) - 0 can
// be a phantom slot on Windows, so those five silently never responded to
// a real controller. Resolving everything through __joystick_2_gamepad(0)
// (the same real-slot lookup left/right/up/down already used) and reading
// every action from global.joyXVal uniformly fixes both: the SETTINGS
// menu's gamepad rebind rows now actually control gameplay.
var _gp = __joystick_2_gamepad(0);
var start_button = false;
var jump_button = false;
var attack_button = false;
var item_button = false;
var run_button = false;
var bomb_button = false;
var rope_button = false;
var flare_button = false;
var pay_button = false;
var _rawLeft = false;
var _rawRight = false;
var _rawUp = false;
var _rawDown = false;

if (gamepad_is_connected(_gp))
{
    start_button = gamepad_button_check(_gp, gp_start);

    jump_button   = gamepad_button_check(_gp, global.joyJumpVal);
    attack_button = gamepad_button_check(_gp, global.joyAttackVal);
    item_button   = gamepad_button_check(_gp, global.joyItemVal);
    run_button    = gamepad_button_check(_gp, global.joyRunVal);
    bomb_button   = gamepad_button_check(_gp, global.joyBombVal);
    rope_button   = gamepad_button_check(_gp, global.joyRopeVal);
    flare_button  = gamepad_button_check(_gp, global.joyFlareVal);
    pay_button    = gamepad_button_check(_gp, global.joyPayVal);

    // D-pad/left-stick movement is fixed, not rebindable - same as keyboard
    // arrow-key movement isn't exposed as a per-direction rebind either
    var _stickDeadzone = 0.3;
    _rawLeft = gamepad_button_check(_gp, gp_padl) or gamepad_axis_value(_gp, gp_axislh) < -_stickDeadzone;
    _rawRight = gamepad_button_check(_gp, gp_padr) or gamepad_axis_value(_gp, gp_axislh) > _stickDeadzone;
    _rawUp = gamepad_button_check(_gp, gp_padu) or gamepad_axis_value(_gp, gp_axislv) < -_stickDeadzone;
    _rawDown = gamepad_button_check(_gp, gp_padd) or gamepad_axis_value(_gp, gp_axislv) > _stickDeadzone;
}

/////////////
// START
/////////////
if (start)
{
    if (start_button) start = true;
    else { start = false; startReleased = true; }
}
else
{
    if (start_button) { start = true; startPressed = true; }
    else start = false;
}

/////////////
// LEFT / RIGHT / UP / DOWN
/////////////
if (left) { left = _rawLeft; if (not left) leftReleased = true; }
else { left = _rawLeft; if (left) leftPressed = true; }

if (right) { right = _rawRight; if (not right) rightReleased = true; }
else { right = _rawRight; if (right) rightPressed = true; }

if (up) { up = _rawUp; if (not up) upReleased = true; }
else { up = _rawUp; if (up) upPressed = true; }

if (down) { down = _rawDown; if (not down) downReleased = true; }
else { down = _rawDown; if (down) downPressed = true; }

/////////////
// JUMP
/////////////
if (jump)
{
    if (jump_button) jump = true;
    else { jump = false; jumpReleased = true; }
}
else
{
    if (jump_button) { jump = true; jumpPressed = true; }
    else jump = false;
}

/////////////
// ATTACK
/////////////
if (attack)
{
    if (attack_button) attack = true;
    else { attack = false; attackReleased = true; }
}
else
{
    if (attack_button) { attack = true; attackPressed = true; }
    else attack = false;
}

////////////
// ITEM
////////////
if (item)
{
    if (item_button) item = true;
    else { item = false; itemReleased = true; }
}
else
{
    if (item_button) { item = true; itemPressed = true; }
    else item = false;
}

////////////
// RUN
////////////
run = run_button;

////////////
// BOMB
////////////
if (bomb)
{
    bomb = bomb_button;
    if (not bomb) bombReleased = true;
}
else
{
    bomb = bomb_button;
    if (bomb) bombPressed = true;
}

////////////
// ROPE
////////////
if (rope)
{
    rope = rope_button;
    if (not rope) ropeReleased = true;
}
else
{
    rope = rope_button;
    if (rope) ropePressed = true;
}

////////////
// FLARE
////////////
if (flare)
{
    flare = flare_button;
    if (not flare) flareReleased = true;
}
else
{
    flare = flare_button;
    if (flare) flarePressed = true;
}

////////////
// PAY
////////////
if (pay)
{
    pay = pay_button;
    if (not pay) payReleased = true;
}
else
{
    pay = pay_button;
    if (pay) payPressed = true;
}
