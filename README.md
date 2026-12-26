# 🌲 Forest in Godot 4
## 📦 Note Project Files

This is a **completely free forest project** created by **GW Tuts (Lakshman)** using **Godot 4.6.3 Stable**.

## 📥 Download & Explore

Download the complete project and explore how the forest scene is built.

## External links for same project

* 🌲 **Forest Project:** [Download Project](https://www.jioaicloud.com/l/?u=jpWfO_Dll7JiDL-8gJh56YJTN_VyHrlcCjJT1QOiJgDAz8bwI9Xkh2ogklitFfXYjqE)
* 🌲 **Forest Project Gdrive:** [Download Project](https://drive.google.com/file/d/1UegpkndUXeJBsSgC892f61-IOjFZljog/view?usp=sharing)
* 💻 **GitHub Repository:** [View on GitHub](https://github.com/Lakshman-YT/Forest-Godot4)

The project is hosted on the cloud and is **100% free to download**.

## 🐎 Support My Work

If you would like to support me and get a learning resource for a **horse controller project in Godot**, check out my paid Horse Project.

It includes beginner-friendly resources and additional content to help you learn and experiment with Godot.

* 🐎 **Horse Project:** [Buy on itch.io](https://gw-tuts.itch.io/horse-controller)

Check the itch.io page for more information about what's included.

## 🎥 Video Showcase

Want to see the forest project in action before downloading it?

▶️ **Watch the video:** [YouTube](https://youtu.be/4Uo1eoZrig8)

## 🖼️ Images of the Game

### Image 1
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/3.jpg" width="600">

### Image 2
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/1.jpg" width="600">

### Image 3
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/2.jpg" width="600">

### Image 4
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/4.jpg" width="600">

### Image 5
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/5.jpg" width="600">

### Image 6
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/6.jpg" width="600">

### Image 7
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/7.jpg" width="600">

### Image 8
<img src="https://github.com/Lakshman-YT/Forest-Godot4/blob/main/images/8.jpg" width="600">


---

# ROYAL SURVIVAL 3D (integrated prototype)

This fork now launches the ROYAL SURVIVAL 3D prototype while preserving the original forest environment project.

## Open the game
- Use Godot 4.6.x.
- Open this repository's root folder (the folder containing `project.godot`).
- Allow Godot to import assets and native add-ons.
- Run the project. Main scene: `res://royal_survival/scenes/main.tscn`.

## Prototype features
- Original forest world scene, terrain, vegetation, rocks, water, sky and ambience.
- Android-oriented touch movement controls and jump.
- Third-person / first-person camera toggle.
- Health, hunger, thirst and expanded inventory (wood, stone, fiber, berries, raw/cooked meat).
- Wildlife prototype: deer and boar flee from the player; wolves approach and attack; animals can be hunted for meat.
- Crafting recipes: campfire, stone axe, wooden shelter and cooked meat.
- Local JSON save/load for player position, survival stats and inventory.

## Important status
This remains an early prototype, not a finished commercial game. Wildlife uses placeholder capsule models and simple steering AI; crafting stations/tools are prototype representations, and crafted structures are not yet saved. The project has not yet been opened or tested in the Godot editor or exported to APK in this environment. Check the Android export and Terrain3D native extension compatibility on the target device. The original project's third-party asset licences and attribution requirements still apply.


## Current ROYAL SURVIVAL 3D systems
- Original forest world scene, terrain, vegetation, rocks, water, sky and ambience.
- Android-oriented responsive touch controls, jump and first-person / third-person camera toggle.
- Survival loop: health, hunger, thirst, food, water consumption and respawn.
- Inventory: wood, stone, fiber, berries, water, raw meat, cooked meat, hide, rope, bandages, stone axe and stone pickaxe.
- Wildlife AI: deer flee, boars defend themselves, wolves pursue and attack; hunted animals drop meat and hide.
- GLB animal loader with animation state selection for idle, walk/run, attack and death clips. Download/import the CC0 models using `royal_survival/assets/animals/README.md`; model files are not bundled yet.
- Resource harvesting component: attach `royal_survival/scripts/harvestable.gd` to suitable StaticBody3D resource scenes.
- Crafting: campfire, stone axe, stone pickaxe, rope, bandage, wooden shelter and cooked meat.
- World building: campfires and shelters are placed in the world and their positions are saved.
- Starter quests with objectives and inventory rewards; quest progress is saved.
- Starter quests with objectives and inventory rewards; quest progress is saved.
- Dynamic clear/rain/fog weather prototype, basic day clock and directional-light rotation when a sun light is found.
- Local JSON save/load plus periodic autosave for player stats, inventory, position and built structures.

## Important status — early development
This is a systems prototype, not a finished or verified playable release. Wildlife still uses primitive capsule visuals and steering behavior rather than animated models and navigation meshes. Weather uses a lightweight particle/fog prototype and needs device performance testing. Some forest assets may not have harvest collision/groups configured; water collection requires a water/river collider name or a dedicated source interaction. Shelter and campfire visuals are placeholders. The project has **not** been imported, run, tested, or exported to APK in a Godot environment during these changes. Android plugin/native extension compatibility and performance are unverified. Review the original project's third-party asset licenses and attribution requirements before redistribution or commercial use.

See [the systems and release checklist](royal_survival/scripts/README_SYSTEMS.md) for remaining A-to-Z work.