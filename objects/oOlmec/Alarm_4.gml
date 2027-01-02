toggle = true;
status = BOUNCE;
// debug: same multi-instance duplicate-sound guard as Alarm_1
if (not SS_IsSoundPlaying(global.sndBigJump)) playSound(global.sndBigJump);
if (not SS_IsSoundPlaying(global.sndAlert)) playSound(global.sndAlert);
alarm[6] = 20;
