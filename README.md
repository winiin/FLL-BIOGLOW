# FLL BIOGLOW — Realistic Robotics Simulator

A standalone Godot 4 project inspired by the FLL BIOGLOW season and the user's field/model references.

## Project goals
- Hybrid presentation: detailed LEGO-like robotics on a stylized, atmospheric biological field.
- Desktop and browser targets.
- Drivable robot, orbit camera, mission stations, training score, and sandbox assists.
- Modular path toward a Technic builder, physics-driven mechanisms, and block programming.

## Run locally
1. Install Godot 4.3 or newer.
2. Clone this repository.
3. Import `project.godot` in Godot.
4. Press F6/F5 to run the main scene.

## Controls
- WASD / arrow keys: drive
- Q / E: rotate
- Space: brake
- Drag mouse: orbit camera
- Mouse wheel: zoom
- HUD: switch mission, record training completion, add prototype Technic beams, enable sandbox powers

## Targets
- **Desktop:** export from Godot for Windows, Linux, or macOS using the Godot editor and platform export templates.
- **Web:** configure the Web export preset and export to `web/index.html`. Godot web builds require WebAssembly and the matching export templates; GitHub Pages hosts the resulting static build but does not compile the Godot project itself.

## Important
This is a playable early prototype, not an official FIRST LEGO League scoring tool. Mission names and training points are illustrative. Verify actual challenge models, rules, and scoring against the official season materials. The current field and mechanisms are procedural placeholders and should be replaced/refined against the supplied reference photos during production.

## Roadmap
1. Exact field geometry from reference photos and dimensions.
2. Rigidbody-based drivetrain and articulated mechanisms.
3. Snap-grid Technic part editor with connectors and collision shapes.
4. Mission-specific success conditions based on model states.
5. Visual block programming and autonomous runs.
6. Multiplayer co-op and desktop/web release pipeline.
