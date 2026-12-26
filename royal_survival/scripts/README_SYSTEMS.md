# ROYAL SURVIVAL 3D — systems status

## Implemented prototype systems
- Forest world bootstrapping and Android/mobile renderer configuration.
- First-person / third-person camera toggle and touch movement controls.
- Survival stats: health, hunger, thirst, depletion and respawn.
- Inventory resources and recipe-based crafting.
- Wildlife: deer and boar flee; wolves pursue and attack; hunting yields meat and hide.
- Harvestable resource component for trees, rocks, fiber plants and berry bushes.
- Buildables: campfire and wooden shelter; placed buildables are stored in the local save.
- Local JSON save for player position, survival stats, inventory and placed structures.
- Day clock and basic light rotation when a directional sun is present.

## Prototype limitations (must be addressed before release)
- Download and import the CC0 GLB files listed in `royal_survival/assets/animals/README.md`; the controller is ready to load them but the binary models are not included in the repository yet.
- The boar source has idle/head-turn clips only; full locomotion/death clips still need an upgraded boar rig.
- Animal navigation is lightweight steering, not full NavigationServer pathfinding.
- Water collection currently requires a collider with "water" in its name; add dedicated water-source nodes.
- World vegetation may not have harvest colliders/groups configured yet. Attach harvestable.gd to suitable StaticBody3D resource scenes.
- Crafted shelter/campfire visuals are placeholders; campfire light is not a complete fire simulation.
- Save data is local to one device. No cloud sync, multiplayer or server authority yet.
- Godot import/runtime, Android export, device performance and plugin compatibility still require testing.
- Verify every third-party asset's license and attribution before distribution or commercial use.

## Planned A-to-Z release work
1. Replace primitive wildlife with licensed animated animals and species-specific behaviors.
2. Configure resource nodes throughout the world and add proper tool durability.
3. Add full crafting/inventory panels, item icons, stack limits and equipment slots.
4. Add dedicated water-source scenes, cooking timers, temperature effects, and shelter/weather protection (weather visuals are currently a prototype).
5. Add quests, map/compass, audio feedback, settings and accessibility.
6. Add save migration, backup slots, world-state persistence and crash-safe writes.
7. Profile low-end Android devices; optimize Terrain3D, vegetation LOD, shadows and draw calls.
8. Add optional online accounts, authoritative multiplayer and cloud saves only after offline stability.
9. Run automated headless validation, editor import, Android export and real-device QA.
