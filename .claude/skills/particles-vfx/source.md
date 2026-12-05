# Source

Copied unchanged from [jame581/GodotPrompter](https://github.com/jame581/GodotPrompter),
folder `skills/particles-vfx`, commit `b24a33b742887c8001e9f7e35ce7db7c3f65a957` (vetted 2026-12-05). Only this skill folder was taken,
not the plugin (its session-start hook is not installed).
MIT License: see `LICENSE` in this folder.

Notes for this workspace (not part of the original):
- Known bug in two examples (`references/process-material-basics.md` line 97, `references/vfx-recipes.md` line 35): after `add_point()`, `set_color(1, ...)` recolours the new middle point, so the ramp ends opaque white instead of fading out (checked in Godot 4.7). Set the end with `set_color(g.get_point_count() - 1, ...)` before adding points, or build the Gradient from `offsets`/`colors`.
- Sub-emitters, trails, attractors and collision need the Forward+/Mobile renderer; web exports use Compatibility (use `CPUParticles2D` there, or check).
- Pixel art: small textures, nearest filter, few particles; check they read at 480x270.
