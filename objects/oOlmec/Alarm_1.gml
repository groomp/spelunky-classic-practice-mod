sprite_index = sOlmecStart2;
for (i = 0; i < 6; i += 1)
{
    debris = instance_create(x+32+rand(0,32), y+rand(0,32), oOlmecDebris);
    debris.xVel = rand(1,4);
    debris.yVel = -rand(1,3);
}
// debug: HARD MODE's 3-Olmec fight - per request, fixing the loud noise.
// The intro-skip script fires this alarm directly (event_perform) for
// all 3 Olmec instances in the same frame via its own with(oOlmec) block
// - without this guard, that's 3 simultaneous sndThump plays (plus 2
// more triples from Alarm_2/Alarm_3 the same frame). Guard it the same
// way DROWNING's sndFlame already does elsewhere in this object
if (not SS_IsSoundPlaying(global.sndThump)) playSound(global.sndThump);
with oHawkmanWorship
{
    obj = instance_create(x, y, oHawkman);
    with obj
    {
        status = 98;
        hp = 1;
        xVel = -3;
        yVel = -5;
        counter = 300;
    }
    instance_destroy();
}
with oCavemanWorship
{
    image_index = 0;
    image_speed = 0;
}
alarm[2] = 50;
