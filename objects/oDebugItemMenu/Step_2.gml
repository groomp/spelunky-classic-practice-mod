// debug: reapply locked items on every fresh player instance (new run,
// respawn, or warp). Runs in End Step (after oPlayer1's own Step, and after
// every Create this frame including oLevel's, which unconditionally calls
// scrHoldItem(global.pickupItem) on oPlayer1 and would otherwise clobber
// whatever we just gave). global.debugReapplyLocks is already a one-shot
// flag, set true only at legitimate warp/respawn/new-run trigger points and
// cleared the instant it's consumed below, so that alone is enough to gate
// this - room-placed instances (like oPlayer1) can get the exact same
// instance id again on a repeated warp straight back into the same room, so
// comparing against a remembered "last player id" to detect "a new
// instance" is unreliable and was silently skipping this after a couple of
// warps
if (instance_exists(oPlayer1) and global.debugReapplyLocks)
{
    global.debugReapplyLocks = false;
    for (var j = 0; j < array_length(catalog); j += 1)
    {
        if (locked[j]) scrDebugGiveItem(j);
    }
}
