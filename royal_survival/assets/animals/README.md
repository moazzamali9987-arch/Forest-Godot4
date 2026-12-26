# ROYAL SURVIVAL 3D — Animal models and animation imports

The wildlife code supports these animal model paths:

| Animal | Required GLB filename | Behaviour |
|---|---|---|
| Deer | `deer.glb` | Grazes/wanders; flees from player |
| Wolf | `wolf.glb` | Hunts and attacks |
| Boar | `boar.glb` | Defensive charge |
| Bear | `bear.glb` | Large aggressive predator |
| Fox | `fox.glb` | Small, fast animal; flees |
| Rabbit | `rabbit.glb` | Small animal; flees |

Put downloaded files in `res://royal_survival/assets/animals/`. Rename each GLB exactly as shown. Each GLB should contain a visible mesh and an AnimationPlayer with animation clips.

## Free animated animal packs

1. **Gobkit Free Animal Pack Vol. 1 — CC0**
   https://gobkit.itch.io/gobkit-free-animal-pack
   10 rigged GLB animals: bat, corgi, duck, hippo, rhino, shark and others. Idle, attack, dead and walk actions are baked into one timeline (split clips before expecting separate animation names).

2. **Gobkit Free Animal Pack Vol. 8 — CC0**
   https://gobkit.itch.io/gobkit-free-animal-pack-vol-8
   Includes chimpanzee, black wolf, ibis, eagle, bunny kit, Asian elephant and sun bear. Four baked actions: idle, attack, dead and walk. Suitable sources for `bear.glb` and `rabbit.glb`; split the baked timeline into named clips if needed.

3. **Vuena Free Rigged Low Poly Pets — CC0**
   https://vuena.itch.io/blocky-pets-free
   Free cat, fox and owl, each with 13 clips (idle, walk, run, jump, eat, sit, sleep, attack, call, hit, death and more). Use the fox file as `fox.glb`. The owl is an optional later bird addition.

4. **Vinish.Dev rabbits, mice and squirrels — CC BY 4.0**
   https://vinish.dev/free-3d-models/rabbits-mice-and-squirrels
   Twelve rigged small animals with idle, walk, trot, run, sit-up and sniff. Attribution is required. Use the wild rabbit as an alternative `rabbit.glb`.

5. **Gobkit Free Animal Pack Vol. 5 — CC0**
   https://gobkit.itch.io/gobkit-free-animal-pack-vol-5
   Includes koala, Tasmanian devil, dingo, sea otter, seagull, quail, chick and others. Idle, attack, dead and walk actions are baked into one timeline.

6. **Free sea-life sample — CC0**
   https://vuena.itch.io/ocean-sea-life-free-sample
   Clownfish, sea turtle and crab with 12–13 animation clips each. These need a separate swimming/underwater controller; do not put them into the land wildlife spawner.

7. **Gobkit free animal manifest**
   https://gobkit.com/api/free
   Direct GLB URLs and metadata for its free packs. Check the pack's own README and licence.

## Free human/player animation links

- **KinemIQ Free Game Animations — CC0:** https://github.com/Kinemiq/free-game-animations
- Releases: https://github.com/Kinemiq/free-game-animations/releases
- Preview/library: https://kinemiq.app/free-game-animations/
- **Vinish.Dev character animations — CC BY 4.0:** https://vinish.dev/free-3d-models/character-animations
- **Mixamo:** https://www.mixamo.com/ (free Adobe account; check Adobe terms for use and redistribution)

KinemIQ is the recommended first stop for humanoid idle, walk, run, sprint, jump, fall, landing, hit and death clips. The player controller currently finds clips by name; check the imported GLB's AnimationPlayer names.

## Existing realistic animal sources

- Red deer stag (CC0): https://grab3d.com/models/animals/red-deer-stag/
- Arctic wolf (CC0): https://grab3d.com/models/animals/arctic-wolf/
- Original boar source: https://3dassets.dev/assets/fps-survival-forest-outpost-creature-boar-2eae041a

## Import steps on Android

1. Download the pack ZIP or individual GLB using your phone browser.
2. Extract the ZIP in Android Files.
3. Copy the required GLB into this project's `royal_survival/assets/animals/` folder.
4. Rename it to the exact filename in the table.
5. Open the project in Godot and wait for import to finish.
6. Open the GLB scene. Confirm that it has a mesh, skeleton and AnimationPlayer.
7. Preview idle, walk/run and attack/death clips. Some Gobkit packs bake several actions into a single timeline; split the timeline into individual clips in Blender or Godot before relying on name matching.
8. Run the game and verify scale, facing direction, ground contact and Android frame rate.

## Android performance and licensing

- Prefer mobile LOD files and low-poly models; don't load every animal at once on a phone.
- The code currently spawns eight wildlife instances (deer x2, boar, wolf, bear, fox, rabbit x2).
- CC0 assets can generally be used without attribution, but keep the included LICENSE file. CC BY 4.0 assets require creator attribution.
- Check the exact licence shipped with the downloaded file; don't assume every file on a creator's website shares one licence.

## Honest asset status

The project now has controller paths and AI species support for deer, wolf, boar, bear, fox and rabbit. The external GLB model binaries are not committed in this repository. Until each GLB is imported, the corresponding animal uses the built-in placeholder visual. No Godot runtime or Android APK test has been completed.
