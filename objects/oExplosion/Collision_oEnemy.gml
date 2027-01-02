if (other.type == "Magma Man")
{
    with other
    {
        // debug: oMagma's parent oDetritus self-destroys in its own
        // Create event once instance_number(oDetritus) (which counts
        // oMagma too - GM counts a parent's children together) passes 32,
        // a pre-existing debris cap. With enough simultaneous chaos
        // (RANDOMIZER's enemy swap makes multiple Magma Men/explosions at
        // once far more likely) that cap can be hit right here, so the
        // newly-created flame is already gone before the very next line
        // - check instance_exists() before touching it instead of
        // assuming instance_create() always hands back a live instance
        flame = instance_create(x+8, y-4, oMagma);
        if (instance_exists(flame)) flame.yVel = -rand(1,3);
        flame = instance_create(x+8, y-4, oMagma);
        if (instance_exists(flame)) flame.yVel = -rand(1,3);
        instance_destroy();
    }
}
else if (not other.invincible)
{
    other.hp -= 30;
    if (x < other.x) other.xVel = rand(4,6);
    else other.xVel = -rand(4,6);
    other.yVel = -6;
    other.burning = 50;
}
