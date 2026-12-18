# FLL BIOGLOW — Godot 4 Robotics Simulator

A 3D browser/desktop training game inspired by the BIOGLOW field map and the LEGO mission-model reference photos supplied by the user.

## Core concept

- A forest-and-river challenge field with a research district, base area, and 12 mission stations arranged to follow the supplied field map.
- Twelve distinct LEGO-style mission models inspired by the supplied reference images: rail mechanism, growth loop, nursery gate, leaf spreader, pollinator markers, tree habitat, vine route, branch restoration, yellow wheel, branch lever, sapling nursery, and growing bed.
- A drivable Technic-style robot with a front manipulator.
- Physical mission flow: drive to a model, extend/lift the arm, grab a movable cargo object, carry it, and release it inside the green delivery zone. The game awards training points only when the correct object enters its mission's delivery zone.
- Score, mission progress, and a 2:30 practice timer.

## Controls

- **W / S** — drive forward / reverse
- **A / D** — steer
- **F** — grab / release the nearest mission object
- **R / T** — extend / retract the manipulator
- **C / V** — raise / lower the manipulator
- **Space** — brake
- **Mouse drag** — orbit camera
- **Mouse wheel** — zoom
- HUD buttons provide the same robot controls.

## Run locally

1. Install Godot 4.3 or newer.
2. Clone this repository.
3. Open `project.godot` in Godot.
4. Press F6/F5 to run the main scene.

## Browser version

The GitHub Actions workflow exports the project for Godot Web and deploys it to GitHub Pages:

https://winiin.github.io/FLL-BIOGLOW/

## Scoring note

The displayed points are **training points**, not official FIRST LEGO League points. The 12 model descriptions are based on the supplied visual references, but exact official mission names, rules, and scoring values must be checked against the current season's official challenge guide. This simulator does not claim to be an official scoring system.

## Current scope

This rebuild adds physical pickup/delivery interactions, collision-based mission completion, and a real score counter. It is still a training prototype: the robot arm is a simplified interactive manipulator, not a full LEGO SPIKE hardware simulation. Multiplayer, block-based autonomous programming, and a fully editable Technic CAD-style builder remain future work.
