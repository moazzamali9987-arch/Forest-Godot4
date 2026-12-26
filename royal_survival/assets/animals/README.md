# Animal model import guide — ROYAL SURVIVAL 3D

The wildlife controller now looks for these imported Godot GLB files:

- `deer.glb` — realistic red deer stag, rigged; idle, walk, run, jump and look-around clips.
- `wolf.glb` — realistic arctic wolf, rigged; idle, walk, run, death and howl clips.
- `boar.glb` — forest boar with articulated rigid parts; idle and head-turn clips.

## Free CC0 model downloads

1. Deer (choose the **Rigged** version, preferably the Light quality option):
   https://grab3d.com/dl/red-deer-stag-rigged/red-deer-stag-rigged.glb
   Model page: https://grab3d.com/models/animals/red-deer-stag/
2. Wolf (choose the **Rigged** version, preferably the Light quality option):
   https://grab3d.com/dl/arctic-wolf-rigged/arctic-wolf-rigged.glb
   Model page: https://grab3d.com/models/animals/arctic-wolf/
3. Boar:
   https://cdn.3dassets.dev/assets/32710/v1/model.glb
   Model page: https://3dassets.dev/assets/fps-survival-forest-outpost-creature-boar-2eae041a

The listed model pages identify these assets as CC0/public domain and allow commercial use. Keep the licence/manifest files if the download includes them.

## Put files in this exact folder

`res://royal_survival/assets/animals/`

Rename the downloaded files exactly:

- `deer.glb`
- `wolf.glb`
- `boar.glb`

Open the project in Godot and allow the GLB imports to finish. The wildlife script loads each model automatically when the file exists. It searches the imported AnimationPlayer clips and chooses idle, walk/run, attack or death clips based on the animal AI state.

## Android performance notes

- Start with the Light rigged deer and wolf variants; high-detail versions can be extremely heavy for Android.
- Keep the number of visible animals low until tested on the target phone.
- Use Godot's imported scene preview to verify the model's forward direction and scale. If a particular downloaded model faces the wrong way, adjust its model rotation in `wildlife.gd`.
- The boar source currently supplies idle and head-turn clips, not a full walk/run/death set. It will keep its best available fallback clip while the AI moves it.
- If a model file is absent or fails to import, the script intentionally displays the old capsule placeholder so the game can still start.

## Current boundary

The controller and animation-selection code are committed. The binary GLB downloads are not stored in this GitHub repository yet; they must be downloaded and placed in the folder above before realistic models appear in-game. No Godot runtime test or Android performance test has been completed yet.
