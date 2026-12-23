# Lantern Lane

A cozy 2D walk through a moonlit forest. Guide a tiny lantern-bearing fox home, light
mushroom lanterns, and help sleepy forest friends find the glow.

## Run it

1. Install [Godot 4.8](https://godotengine.org/download/) (Godot 4.x).
2. Clone or download this repository.
3. Open `project.godot` in Godot's Project Manager and press **F6** to play the title
   screen, or **F5** to run the project.

No add-ons, imports, or external assets are required. The first launch may take a few
seconds while Godot imports the small SVG illustrations.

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
- `assets/audio/` — reserved for optional sound assets; lantern chimes are synthesized
  by the game and do not need external files.

## Asset credits

The fox, hand lantern, mushroom lantern, forest friend, owl, and cottage are original
SVG illustrations created for Lantern Lane. The lantern chime is synthesized at runtime.
No third-party art, fonts, or audio are bundled. Godot Engine is distributed under the
MIT license.

## License

Lantern Lane is released under the MIT License. See [LICENSE](LICENSE).
