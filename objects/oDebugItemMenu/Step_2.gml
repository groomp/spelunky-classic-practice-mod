// debug: reapply locked items on every fresh player instance (new run,
// respawn, or warp). Runs in End Step (after oPlayer1's own Step, and after
// every Create this frame including oLevel's, which unconditionally calls
// scrHoldItem(global.pickupItem) on oPlayer1 and would otherwise clobber
// whatever we just gave).
//
// global.debugReapplyLocks is set true by every trigger site in the SAME
// Step that also calls room_goto() - but room_goto doesn't actually switch
// rooms until the current frame's events finish, so if this consumed the
// flag immediately, it would still see the OLD room's oPlayer1 that same
// frame and waste the grant on an instance about to be destroyed by the
// transition, instead of the fresh instance created a moment later
// (confirmed: that's why a locked item never showed up in the hub).
// global.debugReapplyLocksPending defers actual consumption by one full
// frame: this frame just moves the flag over (arm), and only a LATER
// frame - by which point any room transition has already completed -
// actually grants the items.
//
// Once pending, this is already a one-shot flag cleared the instant it's
// consumed, so requiring instance_exists(oPlayer1) alone is enough to gate
// it - room-placed instances (like oPlayer1) can get the exact same
// instance id again on a repeated warp straight back into the same room, so
// comparing against a remembered "last player id" to detect "a new
// instance" is unreliable and was silently skipping this after a couple of
// warps
if (instance_exists(oPlayer1) and global.debugReapplyLocksPending)
{
    global.debugReapplyLocksPending = false;
    for (var j = 0; j < array_length(catalog); j += 1)
    {
        if (locked[j]) scrDebugGiveItem(j);
    }
}

if (global.debugReapplyLocks)
{
    global.debugReapplyLocks = false;
    global.debugReapplyLocksPending = true;
}
