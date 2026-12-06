---
name: sfx-generator
description: >
  Make placeholder 8-bit sound effects (coin, jump, hit, hurt, land, menu select/confirm/cancel,
  footstep, explosion and more) as WAV files for a Godot Games game, with make_sfx.py. Use when a
  game needs a sound effect and has no sound file for it yet, or the user asks to "make a sound",
  "generate sfx", "placeholder sounds". Not for music, mixing or wiring players (godot-audio).
---

# sfx-generator

Synthesizes sfxr-style retro sound effects from presets or parameters, so a game can have sounds
before a real sound pack is chosen. Deterministic: the same preset and `--seed` always give the
same file. Python 3 standard library only.

## Make a sound

```bash
SFX="$PWD/.claude/skills/sfx-generator/scripts/make_sfx.py"
python3 -I "$SFX" --list-presets --pretty | head -50                          # what exists
python3 -I "$SFX" --preset coin --seed 1 --out games/<game>/assets/audio/sfx/coin.wav
python3 -I "$SFX" --preset jump --seed 3 --variations 3 --out "$S/sfx_try/"   # siblings to compare
```

Presets: alarm, blip, cancel, coin, confirm, dash, door, error, explosion, footstep, hit, hurt,
jump, land, laser, pickup, powerup, select, shoot, splash. Tweak one with
`--params '{"freq_start": 600}'` (merged over the preset), `--duration`, `--volume`.

## Rules in this workspace

1. **Try in the scratchpad, keep only the chosen file.** Render variations into the session
   scratchpad; copy the one the user picks into `games/<game>/assets/audio/sfx/<what_it_is>.wav`
   (snake_case, named for the event: `coin_pickup.wav`, not `coin_3.wav`).
2. **Record how it was made** so it can be made again: add a row to the game's
   `assets/CREDITS.md` with the command (preset, seed, params): "made for this game with
   make_sfx.py (MIT tool), output is the game's own".
3. **Import** after adding files: `godot --headless --path games/<game> --import`.
4. **It can't be heard by Claude.** The JSON output (peak/RMS dB, duration, pitch direction,
   ASCII envelope) proves it is not silent, clipped or the wrong length; how it sounds is the
   user's call. Ask them to listen before wiring it everywhere.
5. Play it through the `Effects` bus (see `godot-audio` for players, polyphony and volume).

## Output

One JSON object: `files[]` with `path`, `duration_s`, `peak_db`, `rms_db`, `clipping_ratio`,
`pitch_direction`, and an `envelope` line. `needs_import: true` is a reminder to run the import.
