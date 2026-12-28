// debug: scrSkipOlmecIntroNatural() cranks room_speed (and sets
// global.olmecFixHidden, which both covers the screen in black and mutes
// playSound() directly) to blaze through the automatic BOUNCE->SLAM stretch
// unseen instead of simulating it (collision events like oOlmecSlam's
// gap-carving don't fire from a manual step loop) - restore room_speed the
// instant this fires, since that's the exact real moment control hands off
// either way. Don't clear olmecFixHidden yet though - oOlmec/Step_0.gml's
// olmecFixExitDelay keeps the cover up for a few more, now-normal-speed
// frames first, so the black screen gets real wall-clock time to actually
// be displayed before uncovering (same reasoning as the entry-side delay)
// debug: restore to the GAME SPEED mod setting's configured rate, not a
// hardcoded 30 - otherwise this would silently reset the speed hack back to
// normal every time the Olmec fight's own internal fast-forward hands
// control back (see scrApplyGameSpeed/scrSkipOlmecIntroNatural)
scrApplyGameSpeed();
global.olmecFixExitDelay = 5;

__view_set( e__VW.HBorder, 0, 128 );
__view_set( e__VW.VBorder, 0, 64 );
__view_set( e__VW.XView, 0, 0 );
__view_set( e__VW.Object, 0, oPlayer1 );
oPlayer1.active = true;
status = 0;
counter = 100;
playMusic(global.musBoss, true);
//playSound(global.sndBoss);
