# DO NOT LAND

A top-down arcade shooter made in Processing. You fly a courier plane over a scrolling city while interceptors and rooftop turrets try to shoot you down. Survive for 70 seconds to get the package out of the city. If your hull runs out first, you lose.

Everything on screen is drawn in code. The sketch doesn't load any images.

Originally built for SCAD GAME 220, Summer 2026.

## Controls

| Input | Action |
| --- | --- |
| Mouse | Steer the courier |
| Left click or Space | Start the mission, or fly again after a win or loss |
| Hold left click or Space | Fire (also advances or dismisses the radio messages) |
| Enter | Same as click or Space, except it doesn't repeat fire while held |
| D | Toggle the debug overlay (FPS, hostile count, bank angle) |

## Running it

1. Install [Processing](https://processing.org/download) (version 4).
2. Open `DO_NOT_LAND.pde` in the Processing IDE.
3. Click Run.

Processing wants the sketch folder to have the same name as the main `.pde` file. If you rename `DO_NOT_LAND.pde`, rename the folder to match.

The text uses the font DejaVu Sans Mono Bold Oblique, which ships with most Linux installs but not with Windows or macOS by default. If it's missing, Processing substitutes another font, so the text will look a little different.

## Code layout

- `DO_NOT_LAND.pde`: `setup()`, `draw()`, and input handling. Creates the `Game` object.
- `Game.pde`: start, play, and end states, the HUD, and the mission timer.
- `World.pde`: scrolling ground and the parallax shift when the courier banks.
- `Building.pde`, `BuildingField.pde`: the buildings, drawn as simple 3D-looking prisms and kept in a fixed pool that recycles them.
- `Cloud.pde`, `CloudField.pde`: clouds behind and in front of the courier.
- `Plane.pde`: draws the plane and fakes banking by rotating the wings. Also handles steering toward the mouse.
- `Player.pde`: the courier. Hull, firing cooldown, and brief invulnerability after a hit.
- `Encounter.pde`: enemy spawning, which gets faster as the mission goes on, plus shots and collisions.
- `Hostile.pde`, `Interceptor.pde`, `GroundTurret.pde`: enemy base class and the two enemy types.
- `Shot.pde`: projectiles from the courier and from enemies.
- `RadioBox.pde`: the Star Fox style radio messages and their script.
