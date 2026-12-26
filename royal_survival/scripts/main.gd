extends Node3D

const FOREST := preload("res://world.tscn")
const PLAYER := preload("res://royal_survival/scenes/player.tscn")
const WILDLIFE := preload("res://royal_survival/scripts/wildlife.gd")
const SAVE_PATH := "user://royal_survival_save.json"
var player: CharacterBody3D
var forest_root: Node3D
var hud: Label
var inventory := {"wood": 0, "stone": 0, "berries": 2, "fiber": 0, "raw_meat": 0, "cooked_meat": 0}
var health := 100.0
var hunger := 100.0
var thirst := 100.0
var day_clock := 8.0
var message := "Explore, gather, craft and survive!"
var wildlife_nodes: Array[Node] = []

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
	_build_ui()
	_spawn_wildlife()
	_load_game()
	_refresh_ui()

func _process(delta: float) -> void:
	day_clock = fmod(day_clock + delta * 0.01, 24.0)
	hunger = maxf(0.0, hunger - delta * 0.045)
	thirst = maxf(0.0, thirst - delta * 0.07)
	if hunger <= 0.0 or thirst <= 0.0:
		health = maxf(0.0, health - delta * 0.5)
	if int(Time.get_ticks_msec() / 1000) % 2 == 0:
		_refresh_ui()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(310, 150)
	layer.add_child(panel)
	hud = Label.new()
	hud.add_theme_font_size_override("font_size", 15)
	panel.add_child(hud)
	_button(layer, "FPP / TPP", Vector2(12, 170), func(): player.toggle_camera())
	_button(layer, "HARVEST / HUNT", Vector2(12, 218), _harvest)
	_button(layer, "EAT BERRIES", Vector2(12, 266), _eat)
	_button(layer, "DRINK", Vector2(12, 314), _drink)
	_button(layer, "CRAFT CAMPFIRE", Vector2(12, 362), func(): _craft("campfire"))
	_button(layer, "CRAFT STONE AXE", Vector2(12, 410), func(): _craft("stone_axe"))
	_button(layer, "CRAFT SHELTER", Vector2(12, 458), func(): _craft("shelter"))
	_button(layer, "COOK MEAT", Vector2(12, 506), func(): _craft("cooked_meat"))
	_button(layer, "SAVE", Vector2(12, 554), _save_game)
	var touch = [["▲", Vector2(165, 610), "move_forward"], ["▼", Vector2(165, 700), "move_back"], ["◀", Vector2(112, 655), "move_left"], ["▶", Vector2(218, 655), "move_right"], ["JUMP", Vector2(278, 655), "jump"]]
	for spec in touch:
		var b := Button.new()
		b.text = spec[0]
		b.position = spec[1]
		b.custom_minimum_size = Vector2(52, 48)
		var action: StringName = spec[2]
		b.button_down.connect(func(): Input.action_press(action))
		b.button_up.connect(func(): Input.action_release(action))
		layer.add_child(b)

func _button(layer: CanvasLayer, caption: String, pos: Vector2, action: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.position = pos
	b.custom_minimum_size = Vector2(160, 42)
	b.pressed.connect(action)
	layer.add_child(b)

func _spawn_wildlife() -> void:
	var kinds := ["deer", "deer", "boar", "wolf"]
	var offsets := [Vector3(9, 0, -7), Vector3(-12, 0, 10), Vector3(15, 0, 14), Vector3(-17, 0, -12)]
	for i in range(kinds.size()):
		var animal = WILDLIFE.new()
		animal.animal_kind = kinds[i]
		animal.player = player
		animal.dropped.connect(_on_wildlife_dropped)
		add_child(animal)
		animal.global_position = player.global_position + offsets[i]
		wildlife_nodes.append(animal)


func _on_player_damaged(amount: float) -> void:
	health = maxf(0.0, health - amount)
	message = "A predator attacked you!"
	_refresh_ui()

func _on_wildlife_dropped(resource: String, amount: int) -> void:
	inventory[resource] = int(inventory.get(resource, 0)) + amount
	message = "Hunted wildlife: +%d %s." % [amount, resource]
	_refresh_ui()

func _harvest() -> void:
	var from := player.global_position + Vector3(0, 1.4, 0)
	var to := from + -player.global_transform.basis.z * 5.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		message = "Aim at a tree, rock or animal."
	else:
		var collider = hit.get("collider")
		if collider and collider.is_in_group("wildlife"):
			collider.take_hit()
			message = "You struck the animal. Keep hunting carefully."
		else:
			var label := str(collider.name).to_lower() if collider else ""
			if "rock" in label:
				inventory.stone += 2
				message = "Collected 2 stone."
			elif "tree" in label or "wood" in label:
				inventory.wood += 3
				inventory.fiber += 1
				message = "Collected 3 wood and 1 fiber."
			else:
				inventory.wood += 1
				message = "Collected 1 wood (prototype gathering)."
	_refresh_ui()

func _eat() -> void:
	if inventory.berries > 0:
		inventory.berries -= 1
		hunger = minf(100.0, hunger + 25.0)
		message = "You ate berries."
	elif inventory.cooked_meat > 0:
		inventory.cooked_meat -= 1
		hunger = minf(100.0, hunger + 45.0)
		message = "You ate cooked meat."
	else:
		message = "No food available."
	_refresh_ui()

func _drink() -> void:
	thirst = minf(100.0, thirst + 30.0)
	message = "Water restored (temporary prototype action)."
	_refresh_ui()

func _craft(recipe: String) -> void:
	var costs := {}
	match recipe:
		"campfire": costs = {"wood": 5, "stone": 3}
		"stone_axe": costs = {"wood": 3, "stone": 4, "fiber": 2}
		"shelter": costs = {"wood": 12, "fiber": 6}
		"cooked_meat": costs = {"raw_meat": 1, "wood": 1}
	for item in costs:
		if int(inventory.get(item, 0)) < int(costs[item]):
			message = "Need: " + _cost_text(costs)
			_refresh_ui()
			return
	for item in costs:
		inventory[item] -= int(costs[item])
	match recipe:
		"campfire":
			_place_campfire()
			message = "Campfire crafted. Cooking station ready."
		"stone_axe":
			message = "Stone axe crafted! Tool unlock prototype."
		"shelter":
			_place_shelter()
			message = "Wood shelter built near you."
		"cooked_meat":
			inventory.cooked_meat += 1
			message = "Raw meat cooked."
	_refresh_ui()

func _cost_text(costs: Dictionary) -> String:
	var parts: PackedStringArray = []
	for item in costs:
		parts.append("%s %d" % [item, costs[item]])
	return "Crafting requires " + ", ".join(parts)

func _place_campfire() -> void:
	var fire := OmniLight3D.new()
	fire.name = "CraftedCampfire"
	fire.light_color = Color(1.0, 0.32, 0.08)
	fire.light_energy = 1.6
	fire.omni_range = 7.0
	fire.position = player.global_position + -player.global_transform.basis.z * 2.0 + Vector3.UP
	add_child(fire)

func _place_shelter() -> void:
	var shelter := Node3D.new()
	shelter.name = "CraftedShelter"
	shelter.position = player.global_position + -player.global_transform.basis.z * 3.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.20, 0.12)
	for spec in [[Vector3(0, 1.0, -1.0), Vector3(3.0, 2.0, 0.15)], [Vector3(0, 1.0, 1.0), Vector3(3.0, 2.0, 0.15)], [Vector3(-1.5, 1.0, 0.0), Vector3(0.15, 2.0, 2.0)], [Vector3(1.5, 1.0, 0.0), Vector3(0.15, 2.0, 2.0)], [Vector3(0, 2.0, 0.0), Vector3(3.2, 0.15, 2.2)]]:
		var part := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = spec[1]
		part.mesh = box
		part.position = spec[0]
		part.material_override = mat
		shelter.add_child(part)
	add_child(shelter)

func _save_game() -> void:
	var data := {"inventory": inventory, "health": health, "hunger": hunger, "thirst": thirst, "day_clock": day_clock, "position": [player.position.x, player.position.y, player.position.z]}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		message = "Saved locally on this device."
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
	var saved_inventory: Dictionary = data.get("inventory", inventory)
	for key in inventory:
		inventory[key] = int(saved_inventory.get(key, inventory[key]))
	health = float(data.get("health", health))
	hunger = float(data.get("hunger", hunger))
	thirst = float(data.get("thirst", thirst))
	day_clock = float(data.get("day_clock", day_clock))
	var p = data.get("position", [])
	if p.size() == 3:
		player.position = Vector3(float(p[0]), float(p[1]), float(p[2]))

func _refresh_ui() -> void:
	if is_instance_valid(hud):
		hud.text = "ROYAL SURVIVAL 3D\nHP %d | FOOD %d | WATER %d\nWOOD %d STONE %d FIBER %d\nBERRY %d RAW %d COOKED %d\n%s" % [int(health), int(hunger), int(thirst), inventory.wood, inventory.stone, inventory.fiber, inventory.berries, inventory.raw_meat, inventory.cooked_meat, message]
