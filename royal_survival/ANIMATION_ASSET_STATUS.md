# Animation and character integration status

Updated: 2026-12-26

## Implemented in project source
- Automatic rigged player GLB loader at `royal_survival/assets/player/survivor.glb`.
- Fallback capsule remains when no player model is present.
- Recursive AnimationPlayer discovery.
- Name-based selection for Idle, Walk, Run/Sprint, Jump, Fall, Land, Crouch Idle and Crouch Walk.
- FPP/TPP model visibility toggle.
- Separate physics capsule and visual model root.
- Mobile RUN and CROUCH hold buttons added alongside movement and jump controls.
- Existing wildlife loader still supports deer, wolf and boar GLB paths, with AI-requested idle/walk/run/attack/death clips.
- Asset instructions and licence-record templates.

## Still missing from repository
These are binary model files, not source-code features:
- `royal_survival/assets/player/survivor.glb`
- `royal_survival/assets/animals/deer.glb`
- `royal_survival/assets/animals/wolf.glb`
- `royal_survival/assets/animals/boar.glb`

The project code cannot conjure these model files. They must be downloaded from their creators and imported into the exact paths above. This commit does not claim that any external binary asset has been downloaded or runtime-tested.

## Free source links to evaluate
### Humanoid
- KinemIQ CC0 animations and mannequin: https://github.com/Kinemiq/free-game-animations
- KinemIQ releases: https://github.com/Kinemiq/free-game-animations/releases
- Vinish.Dev (CC BY 4.0 attribution required): https://vinish.dev/free-3d-models/character-animations

### Wildlife
- Red Deer Stag (CC0): https://grab3d.com/models/animals/red-deer-stag/
- Arctic Wolf (CC0): https://grab3d.com/models/animals/arctic-wolf/
- War Boar free rigged character pack: https://github.com/founden-bot/free-rigged-game-characters
- Gobkit Free Animal Pack Vol. 2 (CC0): https://gobkit.itch.io/gobkit-free-animal-pack-vol-2
- Quaternius Animated Animals (CC0, stylized): https://quaternius.itch.io/lowpoly-animated-animals

Some listed realistic models are high-poly and may be too heavy for Android. Prefer reduced/LOD variants and test actual device performance.

## Required verification before APK release
1. Import each GLB in Godot and verify mesh, skeleton, materials and animation clips.
2. Confirm forward direction and ground pivot; tune scale/y-offset if needed.
3. Confirm all required animations are in-place to avoid root-motion drift.
4. Test player locomotion, jump/fall/land, crouch, FPP/TPP and wildlife state changes.
5. Check Android frame rate and memory use on the target phone.
6. Review and preserve each asset's exact licence and attribution.
7. Export and install an Android APK only after Godot editor validation.

## Honest build status
The controller and import hooks are committed as source code. No GLB binary files, Godot runtime validation, Android performance test or APK export are included in this update.
