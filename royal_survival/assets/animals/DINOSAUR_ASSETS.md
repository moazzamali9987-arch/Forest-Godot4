# Dinosaur and Creature Models

ROYAL SURVIVAL 3D currently spawns four dinosaur prototype species:
- Raptor — carnivore, fast predator, requires 5 raw-meat feeds to tame, rideable.
- Triceratops — defensive herbivore, requires 4 berry feeds to tame, rideable.
- Stegosaurus — shy herbivore, requires 4 berry feeds to tame, rideable.
- Rex — dangerous carnivore, requires 5 raw-meat feeds to tame, rideable.

## Expected Godot model files

Place licensed, optimized GLB files here (exact lowercase filenames):
- `res://royal_survival/assets/animals/raptor.glb`
- `res://royal_survival/assets/animals/triceratops.glb`
- `res://royal_survival/assets/animals/stegosaurus.glb`
- `res://royal_survival/assets/animals/rex.glb`

The controller automatically loads these files if present. If a model is missing, a colored capsule placeholder is shown. Dinosaur GLB files are **not included** in this code commit.

## Animation clip names

The current wildlife controller searches clip names for:
- Idle: `idle`, `stand`
- Walking/running: `walk`, `run`, `move`
- Attack: `attack`, `bite`, `charge`
- Death: `death`, `die`, `dead`

For best results, export each creature as a rigged GLB with separate looping idle/walk/run clips and one-shot attack/death clips. Keep mobile geometry optimized (LOD, low material count, compressed textures). Check each asset's license and attribution requirements before redistribution or commercial release.

## Taming and riding controls

1. Move within about 4.5 metres of a creature.
2. Tap **TAME NEARBY**. Carnivores consume raw meat; herbivores consume berries.
3. Repeat feeding until the creature reports that it is tamed.
4. Stand within 5 metres of a tamed dinosaur and tap **RIDE / DISMOUNT**.
5. Use the movement controls to steer; tap **RIDE / DISMOUNT** again to get off.

Taming state and creature positions are included in the local save data. This is an early prototype: feeding is immediate, there is no torpor/knockout system, saddle crafting, breeding, stamina, pack commands, or collision-tested mount animation yet.
