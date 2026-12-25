# Spelunky Classic Practice Mod

**This is a fan-made mod of *Spelunky Classic*, not the official game.** It's built
on top of [yellowafterlife's GameMaker LTS/GMS2 port](https://yal.cc/) of Derek Yu
and Mossmouth's original GMK source, with practice/debug tooling added on top for
speedrunning practice.

## What's different from vanilla

- **Debug item menu** — give, remove, and lock/unlock any item. Locked items are
  automatically regranted after death or a warp, so you can practice with a fixed
  loadout (e.g. Mattock + Jetpack) across repeated attempts. Removing an item also
  clears its lock, so it won't come back on the next death.
- **Instant level warp** — jump straight to any world-level (1-1 through 4-4),
  Black Market, or City of Gold.
- **Seed control** — view, lock, or manually type in a level seed (with normal
  copy/paste support) to practice the same layout repeatedly.
- **OLMEC practice warp** — warps straight into the Olmec fight, skipping his
  scripted intro sequence (statue/cavemen cutscene and automatic bounce-in) while
  preserving pixel-perfect physics and landing position, so you can drill the
  fight itself without replaying the intro every time.
- **Level lock on death** — optionally pins death-retries to warp straight back
  into a specific level instead of Game Over, for repeated practice of one spot.

All of this is debug/practice tooling layered on top of vanilla game logic — the
underlying physics, collision, and level generation are untouched and intended to
match original *Spelunky Classic* behavior exactly.

## Building

Open `SpelunkyClassic-YoYo.yyp` in GameMaker (tested on GameMaker LTS2026) and use
**Build > Create Executable**.

## Credits

- **Derek Yu and Mossmouth, LLC** — original *Spelunky Classic* game and source
  code, released under the Spelunky User License (see [COPYING.txt](COPYING.txt)).
- **[yellowafterlife](https://yal.cc/)** — GMS1 → GameMaker LTS/GMS2 port that this
  mod is built on.

## License

Distributed under the original **Spelunky User License v1.1b** — see
[COPYING.txt](COPYING.txt). Notably: this mod may not be sold, must keep the
license and copyright notices intact, and must not be presented as an official or
unmodified version of the game.
