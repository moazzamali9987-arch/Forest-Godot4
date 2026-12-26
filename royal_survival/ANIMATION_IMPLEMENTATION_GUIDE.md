# ROYAL SURVIVAL 3D — Complete Character & Wildlife Animation Guide

This guide is written for the current Godot 4 project in `moazzamali9987-arch/Forest-Godot4`. It separates features already present in the repository from work still required. It is an implementation guide, not a claim that the animations have already been installed or runtime-tested.

## 1. Current project status

### Already present
- `royal_survival/scripts/player.gd` controls a `CharacterBody3D`, keyboard/touch look input, movement, jump, and FPP/TPP camera switching.
- The current player visual is generated as a blue `CapsuleMesh`. It is a placeholder, not a human character.
- `royal_survival/scenes/player.tscn` is a minimal CharacterBody3D scene with the player script.
- `royal_survival/scripts/wildlife.gd` can load `deer.glb`, `wolf.glb`, and `boar.glb`, find an AnimationPlayer, and choose clips by name.
- Wildlife AI already requests idle, walk, run, attack, and death states. Actual motion depends on the clips supplied by each model.
- `royal_survival/assets/animals/README.md` lists animal download locations and exact filenames.

### Not yet present / not verified
- The three animal GLB files are not committed to the repository.
- The player is not yet a rigged humanoid and has no human animation clips.
- There is no player AnimationTree/state machine yet.
- No Godot editor import, gameplay, or Android performance test has been completed in this environment.

## 2. Recommended project folders

Keep the existing folders and add:

```text
royal_survival/
  assets/
    animals/
      deer.glb
      wolf.glb
      boar.glb
    player/
      survivor.glb
      LICENSES.md
  scenes/
    main.tscn
    player.tscn
  scripts/
    main.gd
    player.gd
    wildlife.gd
  animations/
    player_animation_notes.md
```

Use one rigged player model that includes a humanoid skeleton and animation clips if possible. Prefer GLB/glTF 2.0 because Godot recommends glTF for animated 3D scenes. Keep the asset's licence text or source URL in `LICENSES.md`. Do not assume every free download permits commercial redistribution.

## 3. Add the animal models

Download the models using the links in `assets/animals/README.md`. On the Android phone:
1. Open the animal model page in the browser.
2. Download the preferred lightweight/rigged GLB variant for deer and wolf. Download the boar GLB.
3. Open the phone's Downloads folder.
4. In the file manager, copy or move each file into the project's exact folder: `royal_survival/assets/animals/`.
5. Rename the files exactly to `deer.glb`, `wolf.glb`, and `boar.glb`. Do not add spaces or suffixes such as `(1)`.
6. Return to Godot and open the project. Wait for the FileSystem import to finish. If the files do not appear, use the FileSystem dock's refresh/rescan option or reopen the project.
7. Tap each GLB in the FileSystem and open its imported scene preview. Confirm the mesh, materials, skeleton and animations exist.
8. In the Import dock, keep animation import enabled. Start with the default 30 FPS animation sampling; higher sampling rates increase data size and are usually unnecessary for a mobile game.
9. Reimport if you change import settings.

### Animal animation clip expectations

| Animal | Preferred clips | Current controller behavior |
|---|---|---|
| Deer | Idle, Walk, Run/Gallop, Jump, Look Around | Idle while resting; walk/run while moving; flee at higher speed |
| Wolf | Idle, Walk, Run, Howl, Attack/Bite, Death | Patrol, chase, attack, and death |
| Boar | Idle, Head Turn; ideally Walk, Run/Charge, Attack, Death | Current source model only has idle/head-turn; AI movement can move it, but it will not have true leg locomotion until a model with locomotion clips is supplied |

The current loader matches clip names using keywords. If a model uses unusual names, either rename clips in the import settings or update the keyword list in `wildlife.gd`. Confirm exact imported clip names in the Animation panel; never assume a clip exists just because a model page describes it.

### Animal visual checks
- Confirm the animal stands on the ground, not above or below it.
- Confirm it faces the direction it moves. The current loader rotates the imported model by 180 degrees because it assumes the GLB faces +Z while the controller faces -Z. Remove or change that rotation if the actual model faces differently.
- Adjust `MODEL_SCALES` in `wildlife.gd` only after comparing the model with the player capsule and terrain.
- Check that the animal collision capsule surrounds the body without being excessively large.
- If no GLB is present or loading fails, the current script intentionally uses a capsule placeholder.

## 4. Add a rigged human player

The current player script creates a capsule visual at runtime. To add a human:
1. Obtain a rigged humanoid GLB that includes a Skeleton3D and in-place animation clips. Prefer a low/medium-poly mobile model with a single material set and modest texture sizes.
2. Confirm the licence permits your intended use. Record the source and licence in `royal_survival/assets/player/LICENSES.md`.
3. Copy the file into `royal_survival/assets/player/` and name it `survivor.glb`.
4. Open the GLB in Godot and verify that it has a Skeleton3D and an AnimationPlayer. Preview each animation.
5. Confirm the character's default pose is upright and the model's forward direction is known.
6. Confirm animation clips are in-place (the character's root does not travel forward during a walk/run clip). The CharacterBody3D script should control actual movement. Using root-motion clips without extracting root motion can cause the character to slide or move twice.
7. Use a separate visual child node under the CharacterBody3D so the physics body remains stable when the model scale, rotation, or animation changes.

### Recommended player scene tree

```text
Survivor (CharacterBody3D)   [player.gd]
  CollisionShape3D
  VisualRoot (Node3D)        [model offset/rotation/scale]
    SurvivorModel (instance of survivor.glb)
      Skeleton3D
      MeshInstance3D(s)
      AnimationPlayer
  CameraPivot (Node3D)
    Camera3D
```

Do not put the camera under a bone that moves with the head. Keep it under the physics character/camera pivot. This makes FPP/TPP switching and collision handling easier.

### Important player script change

The current script declares `model: MeshInstance3D` and creates a `CapsuleMesh`. A rigged GLB root is normally a `Node3D`, not a MeshInstance3D. When replacing the capsule:
- Change the visual reference to `Node3D` (for example, `visual_root: Node3D`).
- Instance `survivor.glb` under `VisualRoot`.
- Find the AnimationPlayer recursively, just as the wildlife script does.
- Remove the generated blue capsule visual, but keep the CharacterBody3D and CollisionShape3D.
- Keep collision dimensions independent of the visual model. Do not use the skeleton as the physics collision shape.
- Set the visual model's scale/rotation/vertical offset in the VisualRoot, not on the CharacterBody3D.

## 5. Player animation list and behavior

Use these animation states as the target design:

| State | When to play | Transition |
|---|---|---|
| Idle | No movement input and grounded | Walk/run when movement begins |
| Walk | Ground movement at normal speed | Idle or Run |
| Run/Sprint | Sprint input while moving | Walk/Idle |
| Jump Start | Jump pressed while grounded | Jump Loop |
| Fall | Character is airborne and descending | Land |
| Land | Just returned to floor | Idle/Walk |
| Crouch Idle | Crouch pressed, not moving | Crouch Walk |
| Crouch Walk | Moving while crouched | Crouch Idle |
| Swim | In water and moving | Swim Idle / Swim |
| Gather | Harvest action triggered | Return to locomotion |
| Attack | Melee action triggered | Return to locomotion |
| Hit | Player takes damage | Return to locomotion |
| Death | Health reaches zero | Respawn flow |

Start with Idle, Walk, Run, Jump, Fall and Land. Add crouch, swim, gather, attack, hit and death after the basic locomotion works. Do not leave missing animations as hard errors: fall back to Idle or the closest available clip and print a warning.

## 6. Build the player AnimationTree

For a basic first pass, an AnimationPlayer can play one clip at a time. For smoother movement, use an AnimationTree with a StateMachine:
1. Select the imported player scene and confirm the AnimationPlayer contains the clips.
2. In the player scene, add an AnimationTree node beside or under the imported model.
3. Set its Animation Player property to the model's AnimationPlayer.
4. Enable Active.
5. Set Tree Root to AnimationNodeStateMachine.
6. Add states for Idle, Walk, Run, Jump, Fall, Land, Crouch, Swim, Gather, Attack, Hit and Death as clips become available.
7. Connect the states with transitions. Use short cross-fades for locomotion; use clear one-shot transitions for attack, gather, hit and death.
8. In `player.gd`, update the state from the physics conditions: grounded/airborne, movement speed, crouch, swimming, and action signals.
9. Avoid starting the same clip every frame. Change the state only when it differs from the current state.
10. Test every transition, especially Jump → Fall → Land and Run → Idle.

Godot's AnimationTree is designed for blending and state-machine control. If animations are shared across different humanoid skeletons, bone names alone are not enough: bone rest poses and hierarchy must also match. Use the SkeletonProfileHumanoid retargeting workflow when required.

## 7. FPP and TPP animation setup

### Third-person
- Show the full character model.
- Play full-body locomotion and action animations.
- Rotate the visual body toward movement direction, while keeping camera yaw controlled by the camera pivot.
- Keep the collision capsule centered on the character.

### First-person
- Hide the full body or use a dedicated first-person arms mesh to prevent the head/torso from blocking the camera.
- Use first-person hand/arm animations for gathering, holding tools, attacking and item use.
- Keep the same CharacterBody3D movement and camera controls.
- Do not simply move the third-person camera inside the full head mesh; this causes clipping.

A later polish pass can synchronize first-person arms and third-person full-body actions using the same action signals.

## 8. Movement and animation logic

The player controller should calculate movement first, then select animation. Example logic (adapt names to the actual imported clips and AnimationTree paths):

```gdscript
var horizontal_speed := Vector2(velocity.x, velocity.z).length()

if not is_on_floor():
    if velocity.y > 0.0:
        set_player_state("jump")
    else:
        set_player_state("fall")
elif horizontal_speed < 0.15:
    set_player_state("idle")
elif sprinting:
    set_player_state("run")
else:
    set_player_state("walk")
```

This is a state-selection example, not a complete replacement for the existing player controller. Add landing detection by remembering the previous frame's grounded state. Action animations should be requested by signals from harvesting, crafting, tool use and damage systems.

## 9. Mobile touch controls

Keep the existing mobile controls and connect them to the same input actions used by keyboard controls:
- Left virtual stick / directional buttons: movement.
- Right-side drag: camera look.
- Jump button: jump action.
- Sprint button: hold-to-sprint.
- Crouch button: toggle or hold crouch.
- Action button: harvest / interact.
- Attack button: melee.
- Camera button: FPP/TPP switch.

Use the same state logic for touch and keyboard. Do not create separate animation code for each input method.

## 10. Android performance settings

Start conservative:
- Use lightweight/low-detail animal and player models.
- Keep animation sampling at 30 FPS unless a specific clip visibly needs more.
- Limit visible animated wildlife and avoid dozens of high-detail rigs at once.
- Use compressed textures and avoid unnecessarily large 4K maps.
- Prefer simple collision capsules over detailed per-bone collision.
- Avoid expensive real-time shadows on every animal.
- Use distance-based animation updates: nearby animals get full animation; distant animals can use simpler updates or pause animation.
- Test on the actual Android phone after import. A model that imports successfully may still be too heavy at runtime.

## 11. Troubleshooting

| Problem | Likely cause | Fix |
|---|---|---|
| Animal appears as capsule | GLB absent, wrong filename/path, or import failed | Check exact path and FileSystem import |
| Model visible but frozen | No AnimationPlayer, clips not imported, or wrong clip names | Inspect imported scene and animation list |
| Model faces backward | Forward-axis mismatch | Adjust VisualRoot/model Y rotation |
| Model floats or sinks | Origin/pivot offset | Adjust VisualRoot Y position |
| Character moves but legs do not | Player still uses capsule or animation state not connected | Add rigged model and AnimationTree |
| Character slides while walking | Walk clip is not in-place or speed differs | Use in-place clip and tune walk speed |
| Camera is inside the head | Full body visible in FPP | Hide body or use first-person arms |
| Bones distort when reusing animations | Skeleton hierarchy/rest pose mismatch | Retarget with SkeletonProfileHumanoid |
| Android stutters | High polygon count, too many rigs, large textures/shadows | Use lightweight models and reduce active animated actors |

## 12. Recommended implementation order

1. Add and import deer, wolf and boar GLBs.
2. Verify their scale, facing direction and actual animation clip names.
3. Replace the player capsule with one rigged humanoid GLB.
4. Implement player Idle, Walk and Run first.
5. Implement Jump, Fall and Land.
6. Verify FPP/TPP visibility and camera clipping.
7. Add Gather, Attack, Hit and Death.
8. Add crouch and swim only after the core states work.
9. Add distance-based wildlife animation/performance controls.
10. Test the complete project on Android and fix import/runtime errors before exporting an APK.

## 13. Official Godot references

- Importing 3D scenes and GLB/glTF: https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html
- Import configuration and animation settings: https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html
- AnimationTree and state machines: https://docs.godotengine.org/en/4.8/tutorials/animation/animation_tree.html
- Humanoid skeleton retargeting: https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/retargeting_3d_skeletons.html

**Important:** This guide describes the target implementation. The current repository still uses a capsule player and the animal GLB files are not bundled. The guide does not certify that the game has been run or tested in Godot.
