// debug: a player-fired bullet (owner set in scrUseItem.gml) never hurts its
// own shooter - this was easy to trigger with the Machine Gun's rapid fire,
// but the user confirmed it's reproducible with the base Pistol too, so this
// is a pre-existing bug this fixes for every bullet-firing weapon, not just
// the new one
if (other.id != owner and other.sprite_index != sPExit and other.sprite_index != sDamselExit and other.sprite_index != sTunnelExit and not global.godMode)
{
    if (global.plife > 0)
    {
        global.plife -= 4;
        if (global.plife <= 0 and isRealLevel()) global.enemyDeaths[19] += 1;
    }
    
    other.xVel = xVel;
    other.yVel = -4;

    with other
    {
        instance_create(x, y, oBlood);
        stunned = true;
        stunTimer = 20;
    }

    playSound(global.sndHurt);
    instance_destroy();
}

