# Lantern Lane

A cozy 2D walk through a moonlit forest. Guide a tiny lantern-bearing fox home, light
mushroom lanterns, and help sleepy forest friends find the glow.

The walk winds through three stages: **Mosslight Meadow** (3 lanterns),
**Willowglass Bend** (5), and **Starfall Hollow** (7). Each light chimes a little higher
and sends another firefly along with you. Light every mushroom, then follow the path to
the cottage. There are no timers or fail states.

## Run it

1. Install [Godot 4.8](https://godotengine.org/download/) (Godot 4.x).
2. Clone or download this repository.
3. Open `project.godot` in Godot's Project Manager and press **F5** to play.

No add-ons or external assets are required; Godot imports the small SVG illustrations
automatically the first time the project opens.

## Controls

| Action | Keys |
| --- | --- |
| Walk | Arrow keys or WASD |
| Hop | Shift or J |
| Light a nearby mushroom lantern | Space |

There are no timers or fail states. If you pause for a while, the owl offers a gentle
directional hint.

## Project layout

- `scenes/` — title, forest, player, lantern, friend, and ending scenes.
- `scripts/` — movement, world, game flow, UI, and ambient effects.
- `assets/art/` — original vector illustrations used in the game.
- `tests/` — focused stage tests, a full-campaign test, and editor preview scenes for
  stages two and three.

To preview a later stage directly in the editor, open `tests/preview_stage_2.tscn` or
`tests/preview_stage_3.tscn` and press **F6**.

## Asset credits

The fox, hand lantern, mushroom lantern, forest friend, owl, and cottage are original
SVG illustrations created for Lantern Lane. The lantern chime is synthesized at runtime.
No third-party art, fonts, or audio are bundled. Godot Engine is distributed under the
MIT license.

## License

Lantern Lane is released under the MIT License. See [LICENSE](LICENSE).
