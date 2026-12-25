//if global.gamepadOn{}

// debug: the gamepad slot found at startup (__init_joystick) can be wrong if
// the controller wasn't finished enumerating yet, or it can disconnect and
// get reassigned to a different slot on reconnect - keep it current
if (not gamepad_is_connected(global.__jstick_pad1))
{
    var _found = scrFindConnectedGamepadSlot();
    if (_found >= 0) global.__jstick_pad1 = _found;
}

joyid=0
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
jump_button=true;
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

jump_button = false;
attack_button = false;
item_button = false;
left_button = false;
right_button = false;
up_button = false;
down_button = false;
start_button = false;

count += 1;

// debug: use the dynamically-detected gamepad slot instead of guessing a
// fixed range, so this works regardless of which slot the real controller
// ends up in on a given machine
// controller layout (PS naming): Cross=jump, Square=whip, Circle=bomb,
// Triangle=rope, L1=item cycle
var i = __joystick_2_gamepad(0);
if (gamepad_is_connected(i))
{
    if( gamepad_button_check(i, gp_start ) ) start_button=true;
    if( gamepad_button_check(i, gp_face1 ) ) jump_button=true;
    if( gamepad_button_check(i, gp_face3 ) ) attack_button=true;
    if( gamepad_button_check(i, gp_shoulderl ) ) item_button=true;
}


{
    if (start)
    {       
        if(start_button){
            start=true;
        }else{
            start=false;
            startReleased=true;
        }
    }
    else
    {       
        if(start_button){
            start=true;
            startPressed=true;
        }else{
            start=false;
        }
    }
    
    /////////////
    // LEFT / RIGHT / UP / DOWN
    // debug: read the D-pad + left stick directly through the modern
    // gamepad_* API, resolved to the real connected gamepad slot the same
    // way joystick_direction()/joystick_pov() do (slot 0 can be a phantom
    // device on Windows - __joystick_2_gamepad() finds the real one)
    /////////////

    var _gp = __joystick_2_gamepad(joyid);
    var _stickDeadzone = 0.3;
    var _rawLeft = gamepad_button_check(_gp, gp_padl) or gamepad_axis_value(_gp, gp_axislh) < -_stickDeadzone;
    var _rawRight = gamepad_button_check(_gp, gp_padr) or gamepad_axis_value(_gp, gp_axislh) > _stickDeadzone;
    var _rawUp = gamepad_button_check(_gp, gp_padu) or gamepad_axis_value(_gp, gp_axislv) < -_stickDeadzone;
    var _rawDown = gamepad_button_check(_gp, gp_padd) or gamepad_axis_value(_gp, gp_axislv) > _stickDeadzone;

    if (left)
    {
        left = _rawLeft;
        if (not left) leftReleased = true;
    }
    else
    {
        left = _rawLeft;
        if (left) leftPressed = true;
    }

    if (right)
    {
        right = _rawRight;
        if (not right) rightReleased = true;
    }
    else
    {
        right = _rawRight;
        if (right) rightPressed = true;
    }

    if (up)
    {
        up = _rawUp;
        if (not up) upReleased = true;
    }
    else
    {
        up = _rawUp;
        if (up) upPressed = true;
    }

    if (down)
    {
        down = _rawDown;
        if (not down) downReleased = true;
    }
    else
    {
        down = _rawDown;
        if (down) downPressed = true;
    }
    
    /////////////
    // JUMP
    /////////////
    
    if(jump)
    {
        if(jump_button ){
            jump = true;
        }else{
            jump = false;
            jumpReleased=true;
        }
    }
    else
    {
        if(jump_button ){
            jump = true;
            jumpPressed=true;
        }else{
            jump = false;
        }
    }
    
    /////////////
    // ATTACK
    /////////////
    
    if (attack)
    {
        if( attack_button ){
            attack=true;
        }else{
            attack=false;
            attackReleased=true;
        }
    }
    else
    {
        if( attack_button ){
            attack=true;
            attackPressed=true;
        }else{
            attack=false;
        }
    }
    
    ////////////
    // ITEM
    ////////////
    
    if (item)
    {
        if( item_button ){
            item=true;
        }else{
            item=false;
            itemReleased=true;
        }
    }
    else
    {
        if( item_button ){
            item=true;
            itemPressed=true;
        }else{
            item=false;
        }
    }
    
    
    ////////////
    // RUN
    ////////////
    
    if (global.joyRunVal > 0)
        run = joystick_check_button(joyid,global.joyRunVal);
    else if (global.joyRunVal == -1)
    {
        if (joystick_zpos(joyid) > 0.1) run = true;
        else run = false;
    }
    else if (global.joyRunVal == -2)
    {
        if (joystick_zpos(joyid) < -0.1) run = true;
        else run = false;
    }
    
    ////////////
    // BOMB
    ////////////
    
    if (bomb)
    {
        // debug: gp_face4 (Triangle) used to also throw a bomb as a legacy
        // alternate binding, but Triangle is now dedicated to rope
        if (global.joyBombVal > 0)
            bomb = joystick_check_button(joyid,global.joyBombVal);
        else if (global.joyBombVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) bomb = true;
            else bomb = false;
        }
        else if (global.joyBombVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) bomb = true;
            else bomb = false;
        }
        
        if (not bomb) bombReleased = true;
    }
    else
    {
        if (global.joyBombVal > 0)
            bomb = joystick_check_button(joyid,global.joyBombVal);
        else if (global.joyBombVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) bomb = true;
            else bomb = false;
        }
        else if (global.joyBombVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) bomb = true;
            else bomb = false;
        }
        
        if (bomb) bombPressed = true;
    }
    
    ////////////
    // ROPE
    ////////////
    
    if (rope)
    {
        if (global.joyRopeVal > 0)
            rope = joystick_check_button(joyid,global.joyRopeVal);
        else if (global.joyRopeVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) rope = true;
            else rope = false;
        }
        else if (global.joyRopeVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) rope = true;
            else rope = false;
        }
        
        if (not rope) ropeReleased = true;
    }
    else
    {
        if (global.joyRopeVal > 0)
            rope = joystick_check_button(joyid,global.joyRopeVal);
        else if (global.joyRopeVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) rope = true;
            else rope = false;
        }
        else if (global.joyRopeVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) rope = true;
            else rope = false;
        }
        
        if (rope) ropePressed = true;
    }
    
    ////////////
    // FLARE
    ////////////
    
    if (flare)
    {
        if (global.joyFlareVal > 0)
            flare = joystick_check_button(joyid,global.joyFlareVal);
        else if (global.joyFlareVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) flare = true;
            else flare = false;
        }
        else if (global.joyFlareVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) flare = true;
            else flare = false;
        }
        
        if (not flare) flareReleased = true;
    }
    else
    {
        if (global.joyFlareVal > 0)
            flare = joystick_check_button(joyid,global.joyFlareVal);
        else if (global.joyFlareVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) flare = true;
            else flare = false;
        }
        else if (global.joyFlareVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) flare = true;
            else flare = false;
        }
        
        if (flare) flarePressed = true;
    }
    
    ////////////
    // PAY
    ////////////
    
    if (pay)
    {
        if (global.joyPayVal > 0)
            pay = joystick_check_button(joyid,global.joyPayVal);
        else if (global.joyPayVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) pay = true;
            else pay = false;
        }
        else if (global.joyPayVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) pay = true;
            else pay = false;
        }
        
        if (not pay) payReleased = true;
    }
    else
    {
       if (global.joyPayVal > 0)
            pay = joystick_check_button(joyid,global.joyPayVal);
        else if (global.joyPayVal == -1)
        {
            if (joystick_zpos(joyid) > 0.1) pay = true;
            else pay = false;
        }
        else if (global.joyPayVal == -2)
        {
            if (joystick_zpos(joyid) < -0.1) pay = true;
            else pay = false;
        }
        
        if (pay) payPressed = true;
    }
}



