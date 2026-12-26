# ROYAL SURVIVAL 3D — Player Character Asset

## Required file
Place the rigged humanoid GLB at exactly:

`res://royal_survival/assets/player/survivor.glb`

The player controller now checks this path automatically. If the file is absent, the game keeps a temporary capsule so the project can still open.

## Recommended free source
- KinemIQ Free Game Animations (CC0): https://github.com/Kinemiq/free-game-animations
- Releases/downloads: https://github.com/Kinemiq/free-game-animations/releases
- Preview/library: https://kinemiq.app/free-game-animations/

Use the included humanoid mannequin/model and animation clips if the downloaded release provides them in a Godot/glTF-compatible format. Confirm that the release actually contains a GLB model before copying it. Rename the final imported character scene/model file to `survivor.glb`.

Other possible source:
- Vinish.Dev character animations (CC BY 4.0; attribution required): https://vinish.dev/free-3d-models/character-animations

## Required animation names (or names containing these words)
- Idle / Stand
- Walk
- Run / Sprint
- Jump / Takeoff
- Fall / Air
- Land / Landing (optional)
- Crouch Idle / Crouch Walk (optional)
- Gather / Pickup (optional)
- Attack / Hit / Death (optional)

The controller searches clip names and safely falls back to Idle when a requested clip is absent. Imported animation names may differ; inspect the imported GLB in Godot before assuming a clip is available.

## Import on Android
1. Download a compatible GLB using the browser.
2. In the Android file manager, open Downloads.
3. Copy the file into this project's `royal_survival/assets/player/` directory.
4. Rename it exactly `survivor.glb`.
5. Reopen the Godot project and wait for import to finish.
6. Open the GLB scene and verify the mesh, Skeleton3D and AnimationPlayer.
7. Preview Idle, Walk, Run and Jump in Godot.
8. Run the game. In third-person the model should be visible; tap FPP/TPP to switch camera modes.

## Controller tuning
In `royal_survival/scripts/player.gd`:
- `model_scale`: model size
- `model_yaw_degrees`: facing direction correction
- `model_y_offset`: ground/pivot correction
- `walk_speed`, `sprint_speed`, `crouch_speed`: movement tuning

The physics capsule remains separate from the rendered character. Do not replace it with a bone collider.
