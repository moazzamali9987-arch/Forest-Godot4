# ROYAL SURVIVAL 3D — Ultimate Direction

This project combines the existing forest survival prototype with an original creature-survival direction inspired by broad genre mechanics. It does not copy ARK's proprietary source code, maps, character models, sounds, UI, or other copyrighted content.

## Implemented in this update

- Added raptor, triceratops, stegosaurus and rex species to the wildlife controller.
- Added species-based carnivore/herbivore feeding requirements.
- Added multi-feed taming progress.
- Added rideable creature mounting, basic steering and dismount.
- Added TAME NEARBY and RIDE / DISMOUNT HUD actions.
- Added the four dinosaur prototypes to world spawning.
- Added local-save data for spawned wildlife positions and tamed state.

## Existing systems retained

- Forest environment and mobile-first Godot project.
- FPP/TPP player controller and touch movement.
- Health, hunger, thirst, food, water, hunting and harvesting.
- Basic crafting, campfire, shelter and local save.
- Wildlife AI, weather/day cycle and starter quests.

## Planned next development stages

1. Replace dinosaur placeholders with optimized rigged GLB models and verified licenses.
2. Add creature saddles, mounted animations, stamina, mount attack and fall/dismount safety.
3. Add knockout/torpor taming, food preference, taming effectiveness and creature inventory.
4. Add expanded base building: foundations, walls, doors, storage, crafting stations and defensive structures.
5. Add farming, water purification, cooking recipes, armor and equipment durability.
6. Add biome-specific wildlife, navigation/pathfinding and spawn regions.
7. Profile the Terrain3D/native add-ons on Android; provide a mobile fallback where required.
8. Only after offline stability, design authoritative online multiplayer and server-side persistence.

## Important verification status

These changes are source-code commits only. They have not been run in the Godot editor or exported to an Android APK in this environment. The dinosaur GLB files are not bundled, so the new species currently use colored capsule fallback visuals until suitable models are added. Mounting is a basic prototype and requires in-engine testing, especially around camera alignment, collisions, slopes and touch input.
