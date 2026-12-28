// debug: held-item position sync - runs in End Step specifically so
// oPlayer1's position for this frame is guaranteed already final (see the
// comment in Step_0.gml for why Step Normal couldn't guarantee that and
// caused a momentum-proportional "floating" lag while falling/jumping).
if (held)
{
    xVel = 0;
    yVel = 0;
    if (oPlayer1.facing == LEFT) x = oPlayer1.x - 4;
    if (oPlayer1.facing == RIGHT) x = oPlayer1.x + 4;

    if (heavy)
    {
        if (type == "Gold Idol" or type == "Crystal Skull" or type == "Lamp" or type == "Damsel")
        {
            if (oPlayer1.state == DUCKING and abs(oPlayer1.xVel) < 2) y = oPlayer1.y+2;
            else y = oPlayer1.y;
        }
        else
        {
            if (oPlayer1.state == DUCKING and abs(oPlayer1.xVel) < 2) y = oPlayer1.y-2;
            else y = oPlayer1.y-4;
        }
    }
    else
    {
        if (oPlayer1.state == DUCKING and abs(oPlayer1.xVel) < 2) y = oPlayer1.y + 4;
        else y = oPlayer1.y+2;
    }
    depth = 1;

    if (oPlayer1.holdItem == 0)
    {
        held = false;
    }
}
