extends Node3D

const FOREST := preload("res://world.tscn")
const PLAYER := preload("res://royal_survival/scenes/player.tscn")
const WILDLIFE := preload("res://royal_survival/scripts/wildlife.gd")
const QUEST_MANAGER := preload("res://royal_survival/scripts/quest_manager.gd")
const WEATHER_MANAGER := preload("res://royal_survival/scripts/weather_manager.gd")
const SAVE_PATH := "user://royal_survival_save.json"
const RECIPES := {
	"campfire": {"cost": {"wood": 5, "stone": 3}},
	"stone_axe": {"cost": {"wood": 3, "stone": 4, "fiber": 2}},
	"stone_pickaxe": {"cost": {"wood": 2, "stone": 5, "fiber": 2}},
	"rope": {"cost": {"fiber": 4}},
	"bandage": {"cost": {"fiber": 3, "hide": 1}},
	"shelter": {"cost": {"wood": 12, "fiber": 6}},
	"cooked_meat": {"cost": {"raw_meat": 1, "wood": 1}}
}

var player: CharacterBody3D
var quests
var weather
var forest_root: Node3D
var hud: Label
var health_bar: ProgressBar
var hunger_bar: ProgressBar
var thirst_bar: ProgressBar
var inventory := {
	"wood": 0, "stone": 0, "fiber": 0, "berries": 3, "water": 1,
	"raw_meat": 0, "cooked_meat": 0, "hide": 0, "rope": 0,
	"bandage": 0, "stone_axe": 0, "stone_pickaxe": 0
}
var health := 100.0
var hunger := 100.0
var thirst := 100.0
var day_clock := 8.0
var message := "Explore, gather, craft and survive!"
var wildlife_nodes: Array[Node] = []
var saved_wildlife_data: Array = []
var mounted_creature: Node
var placed_structures: Array[Dictionary] = []
var autosave_clock := 0.0
var attack_cooldown := 0.0
var sun: DirectionalLight3D

func _ready() -> void:
	randomize()
	forest_root = FOREST.instantiate()
	add_child(forest_root)
	var old_player := forest_root.get_node_or_null("Player")
	if old_player:
		old_player.queue_free()
	var old_ui := forest_root.get_node_or_null("CanvasLayer")
	if old_ui:
		old_ui.queue_free()
	player = PLAYER.instantiate()
	add_child(player)
	player.global_position = Vector3(116.5, 15.0, 97.25)
	player.connect("health_lost", _on_player_damaged)
	quests = QUEST_MANAGER.new()
	add_child(quests)
	quests.reward_callback = Callable(self, "_on_quest_reward")
	weather = WEATHER_MANAGER.new()
	add_child(weather)
	weather.configure(forest_root, player)
	sun = _find_sun(forest_root)
	_build_ui()
	_load_game()
	_restore_structures()
	_spawn_wildlife()
	_refresh_ui()

func _process(delta: float) -> void:
	day_clock = fmod(day_clock + delta * 0.01, 24.0)
	hunger = maxf(0.0, hunger - delta * 0.035)
	thirst = maxf(0.0, thirst - delta * 0.055)
	if hunger <= 0.0 or thirst <= 0.0:
		health = maxf(0.0, health - delta * 0.65)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if is_instance_valid(sun):
		sun.rotation_degrees.x = (day_clock / 24.0) * 360.0 - 90.0
	autosave_clock += delta
	if autosave_clock >= 60.0:
		autosave_clock = 0.0
		_save_game(false)
	if int(Time.get_ticks_msec() / 1000) % 2 == 0:
		_refresh_ui()
	if health <= 0.0:
		_respawn()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var screen := get_viewport().get_visible_rect().size
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(310, 132)
	layer.add_child(panel)
	var status_box := VBoxContainer.new()
	panel.add_child(status_box)
	health_bar = _make_status_bar(status_box, "HEALTH", Color(0.82, 0.18, 0.16))
	hunger_bar = _make_status_bar(status_box, "HUNGER", Color(0.88, 0.62, 0.12))
	thirst_bar = _make_status_bar(status_box, "THIRST", Color(0.16, 0.48, 0.88))
	hud = Label.new()
	hud.add_theme_font_size_override("font_size", 12)
	status_box.add_child(hud)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(12, 152)
	scroll.size = Vector2(178, maxf(145.0, screen.y - 165.0))
	layer.add_child(scroll)
	var actions := VBoxContainer.new()
	actions.custom_minimum_size.x = 165
	scroll.add_child(actions)
	_add_action(actions, "FPP / TPP", func(): player.toggle_camera())
	_add_action(actions, "ATTACK", _attack_target)
	_add_action(actions, "TAME NEARBY", _tame_nearest)
	_add_action(actions, "RIDE / DISMOUNT", _ride_nearest)
	_add_action(actions, "GATHER / HUNT", _harvest)
	_add_action(actions, "EAT", _eat)
	_add_action(actions, "DRINK WATER", _drink)
	_add_action(actions, "CAMPFIRE", func(): _craft("campfire"))
	_add_action(actions, "STONE AXE", func(): _craft("stone_axe"))
	_add_action(actions, "PICKAXE", func(): _craft("stone_pickaxe"))
	_add_action(actions, "CRAFT ROPE", func(): _craft("rope"))
	_add_action(actions, "MAKE BANDAGE", func(): _craft("bandage"))
	_add_action(actions, "USE BANDAGE", _use_bandage)
	_add_action(actions, "SHELTER", func(): _craft("shelter"))
	_add_action(actions, "COOK MEAT", func(): _craft("cooked_meat"))
	_add_action(actions, "REST AT SHELTER", _rest)
	_add_action(actions, "SAVE", func(): _save_game(true))
	var right_x := maxf(200.0, screen.x - 190.0)
	var base_y := maxf(120.0, screen.y - 145.0)
	var touch = [["▲", Vector2(right_x + 55, base_y), "move_forward"], ["▼", Vector2(right_x + 55, base_y + 88), "move_back"], ["◀", Vector2(right_x, base_y + 44), "move_left"], ["▶", Vector2(right_x + 110, base_y + 44), "move_right"], ["JUMP", Vector2(right_x + 110, base_y - 8), "jump"], ["RUN", Vector2(right_x - 5, base_y - 58), "sprint"], ["CROUCH", Vector2(right_x + 105, base_y + 96), "crouch"]]
	for spec in touch:
		var b := Button.new()
		b.text = spec[0]
		b.position = spec[1]
		b.custom_minimum_size = Vector2(50, 44)
		var action: StringName = spec[2]
		b.button_down.connect(func(): Input.action_press(action))
		b.button_up.connect(func(): Input.action_release(action))
		layer.add_child(b)

func _make_status_bar(parent: VBoxContainer, caption: String, fill_color: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var title := Label.new()
	title.text = caption
	title.custom_minimum_size.x = 58
	title.add_theme_font_size_override("font_size", 11)
	row.add_child(title)
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = true
	bar.custom_minimum_size = Vector2(220, 18)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.corner_radius_top_left = 4
	fill.corner_radius_top_right = 4
	fill.corner_radius_bottom_left = 4
	fill.corner_radius_bottom_right = 4
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)
	return bar

func _add_action(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(160, 38)
	b.pressed.connect(action)
	parent.add_child(b)

func _attack_target() -> void:
	if attack_cooldown > 0.0:
		message = "Wait a moment before attacking again."
		_refresh_ui()
		return
	attack_cooldown = 0.55
	player.play_action("attack")
	var from := player.global_position + Vector3(0, 1.35, 0)
	var to := from + -player.global_transform.basis.z * 3.2
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		message = "Attack missed. Aim at an animal nearby."
	else:
		var target_node = hit.get("collider")
		if target_node and target_node.is_in_group("wildlife"):
			var damage := 1.0
			if inventory.stone_axe > 0:
				damage = 2.0
			target_node.take_hit(damage)
			message = "You attacked the %s for %.0f damage." % [target_node.animal_kind, damage]
		else:
			message = "No animal in range. Craft a stone axe for stronger attacks."
	_refresh_ui()

func _use_bandage() -> void:
	if inventory.bandage > 0:
		inventory.bandage -= 1
		health = minf(100.0, health + 35.0)
		message = "Bandage used. Health restored."
	else:
		message = "You do not have a bandage."
	_refresh_ui()

func _has_nearby_structure(kind: String, distance: float) -> bool:
	for child in get_children():
		if child is Node3D and str(child.name) == "Built_" + kind:
			if child.global_position.distance_to(player.global_position) < distance:
				return true
	return false

func _rest() -> void:
	if _has_nearby_structure("shelter", 7.0):
		day_clock = 7.0
		health = minf(100.0, health + 20.0)
		hunger = maxf(0.0, hunger - 5.0)
		thirst = maxf(0.0, thirst - 5.0)
		message = "You rested in your shelter. Morning has arrived."
	else:
		message = "Build a shelter nearby before resting."
	_refresh_ui()

func _spawn_wildlife() -> void:
	var kinds := ["deer", "deer", "boar", "wolf", "bear", "fox", "rabbit", "rabbit", "raptor", "triceratops", "stegosaurus", "rex"]
	var offsets := [Vector3(9, 0, -7), Vector3(-12, 0, 10), Vector3(15, 0, 14), Vector3(-17, 0, -12), Vector3(22, 0, 8), Vector3(-24, 0, 16), Vector3(6, 0, 22), Vector3(-8, 0, -23), Vector3(28, 0, -18), Vector3(-30, 0, -20), Vector3(34, 0, 25), Vector3(-36, 0, 30)]
	for i in range(kinds.size()):
		var animal = WILDLIFE.new()
		animal.animal_kind = kinds[i]
		animal.player = player
		animal.dropped.connect(_on_wildlife_dropped)
		add_child(animal)
		animal.global_position = player.global_position + offsets[i]
		wildlife_nodes.append(animal)
	for i in range(mini(saved_wildlife_data.size(), wildlife_nodes.size())):
		var saved: Dictionary = saved_wildlife_data[i]
		var animal: Node = wildlife_nodes[i]
		if str(saved.get("kind", "")) == str(animal.animal_kind):
			var p: Array = saved.get("position", [])
			if p.size() == 3:
				animal.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
			animal.is_tamed = bool(saved.get("tamed", false))
			animal.tame_progress = int(saved.get("tame_progress", 0))

func _tame_nearest() -> void:
	var nearest: Node
	var nearest_distance := 4.5
	for animal in wildlife_nodes:
		if not is_instance_valid(animal) or animal.is_tamed:
			continue
		var distance: float = player.global_position.distance_to(animal.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = animal
	if nearest == null:
		message = "Move close to an animal or dinosaur before taming."
		_refresh_ui()
		return
	var food := "raw_meat" if nearest.animal_kind in ["wolf", "bear", "fox", "raptor", "rex"] else "berries"
	if int(inventory.get(food, 0)) <= 0:
		message = "You need %s to tame this creature." % food.replace("_", " ")
		_refresh_ui()
		return
	inventory[food] -= 1
	message = nearest.try_tame(food)
	_refresh_ui()

func _ride_nearest() -> void:
	if is_instance_valid(mounted_creature) and mounted_creature.is_mounted:
		mounted_creature.dismount()
		mounted_creature = null
		message = "You dismounted."
		_refresh_ui()
		return
	var nearest: Node
	var nearest_distance := 5.0
	for animal in wildlife_nodes:
		if not is_instance_valid(animal) or not animal.is_tamed or not animal.rideable:
			continue
		var distance: float = player.global_position.distance_to(animal.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = animal
	if nearest != null and nearest.mount_to(player):
		mounted_creature = nearest
		message = "Mounted %s. Use movement controls to ride; tap again to dismount." % nearest.animal_kind
	else:
		message = "Tame a rideable dinosaur first, then stand close to it."
	_refresh_ui()

func _on_quest_reward(rewards: Dictionary) -> void:
	for item in rewards:
		inventory[item] = int(inventory.get(item, 0)) + int(rewards[item])
	message = "Quest complete! Reward added to inventory."
	_refresh_ui()

func _on_player_damaged(amount: float) -> void:
	health = maxf(0.0, health - amount)
	message = "A predator attacked you!"
	_refresh_ui()

func _on_wildlife_dropped(resource: String, amount: int) -> void:
	inventory[resource] = int(inventory.get(resource, 0)) + amount
	if resource == "raw_meat":
		quests.add_progress("hunt", 1)
	message = "Collected %d %s from wildlife." % [amount, resource]
	_refresh_ui()

func _harvest() -> void:
	var from := player.global_position + Vector3(0, 1.4, 0)
	var to := from + -player.global_transform.basis.z * 5.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		message = "Aim at a resource, water source or animal."
	else:
		var collider = hit.get("collider")
		if collider and collider.is_in_group("wildlife"):
			player.play_action("attack")
			collider.take_hit()
			message = "You hit the animal. Keep your distance from predators."
		elif collider and collider.is_in_group("harvestable"):
			player.play_action("gather")
			var tool_power := 2 if inventory.stone_axe > 0 or inventory.stone_pickaxe > 0 else 1
			if not collider.harvested.is_connected(_on_resource_harvested):
				collider.harvested.connect(_on_resource_harvested)
			message = "Gathering resource..."
			collider.take_hit(tool_power)
		else:
			var label := str(collider.name).to_lower() if collider else ""
			if "water" in label or "river" in label:
				inventory.water += 1
				message = "Filled one water unit."
			elif "rock" in label or "stone" in label:
				inventory.stone += 2
				message = "Collected 2 stone."
			elif "tree" in label or "wood" in label:
				inventory.wood += 3
				inventory.fiber += 1
				quests.add_progress("wood", 3)
				message = "Collected 3 wood and 1 fiber."
			else:
				message = "This object cannot be harvested yet. Add harvestable.gd to it."
	_refresh_ui()

func _on_resource_harvested(resource: String, amount: int) -> void:
	inventory[resource] = int(inventory.get(resource, 0)) + amount
	if resource == "wood":
		quests.add_progress("wood", amount)
	message = "Collected %d %s." % [amount, resource]
	_refresh_ui()

func _eat() -> void:
	if inventory.cooked_meat > 0:
		inventory.cooked_meat -= 1
		hunger = minf(100.0, hunger + 45.0)
		message = "Cooked meat eaten. Hunger restored."
	elif inventory.berries > 0:
		inventory.berries -= 1
		hunger = minf(100.0, hunger + 22.0)
		message = "Berries eaten. A little hunger restored."
	elif inventory.raw_meat > 0:
		inventory.raw_meat -= 1
		hunger = minf(100.0, hunger + 30.0)
		health = maxf(0.0, health - 8.0)
		message = "Raw meat eaten. Hunger restored, but you became sick and lost health."
	else:
		message = "No food available. Gather berries or hunt animals."
		_refresh_ui()
		return
	_refresh_ui()

func _drink() -> void:
	if inventory.water <= 0:
		message = "Find a river/water collider and use GATHER to collect water."
	else:
		inventory.water -= 1
		thirst = minf(100.0, thirst + 40.0)
		message = "You drank water. Thirst restored."
	_refresh_ui()

func _craft(recipe: String) -> void:
	if not RECIPES.has(recipe):
		return
	if recipe == "cooked_meat" and not _has_nearby_structure("campfire", 6.0):
		message = "Build a campfire nearby before cooking meat."
		_refresh_ui()
		return
	var costs: Dictionary = RECIPES[recipe]["cost"]
	for item in costs:
		if int(inventory.get(item, 0)) < int(costs[item]):
			message = _cost_text(costs)
			_refresh_ui()
			return
	for item in costs:
		inventory[item] = int(inventory.get(item, 0)) - int(costs[item])
	match recipe:
		"campfire":
			_place_structure("campfire")
			quests.add_progress("campfire", 1)
			message = "Campfire crafted and placed."
		"stone_axe":
			inventory.stone_axe += 1
			message = "Stone axe crafted. Gathering power increased."
		"stone_pickaxe":
			inventory.stone_pickaxe += 1
			message = "Stone pickaxe crafted. Mining power increased."
		"rope":
			inventory.rope += 1
			message = "Rope crafted."
		"bandage":
			inventory.bandage += 1
			message = "Bandage crafted. Use it when injured."
		"shelter":
			_place_structure("shelter")
			message = "Wooden shelter built and saved with your world."
		"cooked_meat":
			inventory.cooked_meat += 1
			message = "Meat cooked."
	_refresh_ui()

func _cost_text(costs: Dictionary) -> String:
	var parts: PackedStringArray = []
	for item in costs:
		parts.append("%s x%d" % [item, int(costs[item])])
	return "Not enough resources: " + ", ".join(parts)

func _place_structure(kind: String, saved_position: Vector3 = Vector3.INF) -> void:
	var build_position := saved_position
	if build_position == Vector3.INF:
		build_position = player.global_position + -player.global_transform.basis.z * 2.5
	var structure := Node3D.new()
	structure.name = "Built_" + kind
	structure.global_position = build_position
	if kind == "campfire":
		var base := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.55
		mesh.bottom_radius = 0.7
		mesh.height = 0.18
		base.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.13, 0.1)
		base.material_override = mat
		structure.add_child(base)
		var flame := OmniLight3D.new()
		flame.position.y = 0.55
		flame.light_color = Color(1.0, 0.32, 0.08)
		flame.light_energy = 1.4
		flame.omni_range = 8.0
		structure.add_child(flame)
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.32, 0.20, 0.12)
		var parts := [
			[Vector3(0, 1.0, -1.0), Vector3(3.0, 2.0, 0.15)],
			[Vector3(0, 1.0, 1.0), Vector3(3.0, 2.0, 0.15)],
			[Vector3(-1.5, 1.0, 0.0), Vector3(0.15, 2.0, 2.0)],
			[Vector3(1.5, 1.0, 0.0), Vector3(0.15, 2.0, 2.0)],
			[Vector3(0, 2.0, 0.0), Vector3(3.2, 0.15, 2.2)]
		]
		for spec in parts:
			var part := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = spec[1]
			part.mesh = box
			part.position = spec[0]
			part.material_override = mat
			structure.add_child(part)
	add_child(structure)
	placed_structures.append({"kind": kind, "position": [build_position.x, build_position.y, build_position.z]})

func _restore_structures() -> void:
	var saved_structures := placed_structures.duplicate(true)
	placed_structures.clear()
	for item in saved_structures:
		var p: Array = item.get("position", [])
		if p.size() == 3:
			_place_structure(str(item.get("kind", "campfire")), Vector3(float(p[0]), float(p[1]), float(p[2])))

func _find_sun(node: Node) -> DirectionalLight3D:
	if node is DirectionalLight3D:
		return node
	for child in node.get_children():
		var found := _find_sun(child)
		if found:
			return found
	return null

func _respawn() -> void:
	health = 70.0
	hunger = 60.0
	thirst = 60.0
	player.global_position = Vector3(116.5, 15.0, 97.25)
	player.velocity = Vector3.ZERO
	message = "You recovered at the forest starting area."
	_refresh_ui()

func _save_game(show_message: bool = true) -> void:
	var data := {
		"version": 3, "inventory": inventory, "health": health,
		"hunger": hunger, "thirst": thirst, "day_clock": day_clock,
		"position": [player.global_position.x, player.global_position.y, player.global_position.z],
		"structures": placed_structures, "quests": quests.get_save_data(),
		"wildlife": _get_wildlife_save_data()
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		if show_message:
			message = "World saved on this device."
	else:
		message = "Save failed. Check device storage permission."
	_refresh_ui()

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	var saved_inventory: Dictionary = data.get("inventory", {})
	for key in inventory:
		inventory[key] = int(saved_inventory.get(key, inventory[key]))
	health = clampf(float(data.get("health", health)), 0.0, 100.0)
	hunger = clampf(float(data.get("hunger", hunger)), 0.0, 100.0)
	thirst = clampf(float(data.get("thirst", thirst)), 0.0, 100.0)
	day_clock = float(data.get("day_clock", day_clock))
	var p: Array = data.get("position", [])
	if p.size() == 3:
		player.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	placed_structures = data.get("structures", [])
	saved_wildlife_data = data.get("wildlife", [])
	quests.load_save_data(data.get("quests", {}))

func _get_wildlife_save_data() -> Array:
	var result: Array = []
	for animal in wildlife_nodes:
		if not is_instance_valid(animal):
			continue
		var p := animal.global_position
		result.append({
			"kind": animal.animal_kind,
			"tamed": animal.is_tamed,
			"tame_progress": animal.tame_progress,
			"position": [p.x, p.y, p.z]
		})
	return result

func _refresh_ui() -> void:
	if is_instance_valid(health_bar):
		health_bar.value = health
	if is_instance_valid(hunger_bar):
		hunger_bar.value = hunger
	if is_instance_valid(thirst_bar):
		thirst_bar.value = thirst
	if is_instance_valid(hud):
		hud.text = "ROYAL SURVIVAL 3D | %02d:%02d | %s\nWOOD %d STONE %d FIBER %d\nBERRIES %d RAW %d COOKED %d HIDE %d\n%s" % [
			int(day_clock), int(fmod(day_clock * 60.0, 60.0)), weather.get_weather_name(),
			inventory.wood, inventory.stone, inventory.fiber, inventory.berries,
			inventory.raw_meat, inventory.cooked_meat, inventory.hide, quests.get_summary() + "\n" + message
		]

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_save_game(false)
