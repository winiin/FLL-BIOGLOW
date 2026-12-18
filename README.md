# FLL BIOGLOW — Godot 4 Robotics Simulator

A 3D browser/desktop training game rebuilt around the supplied BIOGLOW field map and LEGO mission-model reference photos.

## Original game concept retained

- **Training** — free practice.
- **Time Attack** — 2:30 challenge timer.
- **Strategy** — build a mission route and complete it in order.
- **Adventure** — explore all 12 mission stations.
- **Solo / Team** — one-player play or two-player turn-taking on the same device.
- **Scoreboard** — current score, completed missions, and a locally saved best score.
- **Mission map/list** — 12 stations arranged to follow the supplied numbered field map.

## Physical robot missions

The field includes a forest, river crossings, a research district, and 12 distinct LEGO-style model stations inspired by the supplied photos: rail mechanism, growth loop, nursery gate, leaf spreader, pollinator markers, tree habitat, vine route, branch restoration, yellow wheel, branch lever, sapling nursery, and growing bed.

The robot has a front Technic-style manipulator. Most missions require it to drive to the model, extend/lift its arm, grab a movable object, carry it, and release it inside the green delivery zone. Four model interactions are push-only: the robot must use its chassis to move the gate, wheel/lever parts, or bed cover. The game awards points only when the mission object's physics body enters its delivery zone; there is no manual “complete mission” button.

## Controls

- **W / S** — drive forward / reverse
- **A / D** — steer
- **F** — grab / release a movable object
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

GitHub Actions exports the project for Godot Web and deploys it to GitHub Pages:

https://winiin.github.io/FLL-BIOGLOW/

## Scoring note

Displayed points are **training points**, not official FIRST LEGO League points. The model descriptions and positions are based on the supplied visual references, but exact official mission names, rules, and scoring values must be checked against the current season's official challenge guide. This simulator is not an official scoring system.

## Current scope

This rebuild includes a drivable robot, articulated manipulator controls, pickup and push interactions, collision-based mission completion, score tracking, game modes, team turns, and route planning. It is still a training prototype: the arm is a simplified interactive manipulator rather than a full LEGO SPIKE hardware simulation. Multiplayer networking, block-based autonomous programming, and a fully editable Technic CAD-style builder remain future work.
