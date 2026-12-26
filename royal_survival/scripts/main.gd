extends Node3D

const FOREST := preload("res://world.tscn")
const PLAYER := preload("res://royal_survival/scenes/player.tscn")
const SAVE_PATH := "user://royal_survival_save.json"
var player: CharacterBody3D
var forest_root: Node3D
var hud: Label
var inventory := {"wood": 0, "stone": 0, "berries": 2}
var health := 100.0
var hunger := 100.0
var thirst := 100.0
var day_clock := 8.0
var message := "Welcome to the forest. Survive!"

func _ready() -> void:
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
	_build_ui()
	_load_game()
	_refresh_ui()

func _process(delta: float) -> void:
	day_clock = fmod(day_clock + delta * 0.01, 24.0)
	hunger = maxf(0.0, hunger - delta * 0.09)
	thirst = maxf(0.0, thirst - delta * 0.14)
	if hunger <= 0.0 or thirst <= 0.0:
		health = maxf(0.0, health - delta * 0.5)
	if int(Time.get_ticks_msec() / 1000) % 2 == 0:
		_refresh_ui()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(300, 122)
	layer.add_child(panel)
	hud = Label.new()
	hud.add_theme_font_size_override("font_size", 17)
	panel.add_child(hud)
	_button(layer, "FPP / TPP", Vector2(12, 145), func(): player.toggle_camera())
	_button(layer, "HARVEST", Vector2(12, 197), _harvest)
	_button(layer, "EAT BERRIES", Vector2(12, 249), _eat)
	_button(layer, "DRINK", Vector2(12, 301), _drink)
	_button(layer, "CRAFT FIRE", Vector2(12, 353), _craft)
	_button(layer, "SAVE", Vector2(12, 405), _save_game)
	var touch = [["▲", Vector2(165, 500), "move_forward"], ["▼", Vector2(165, 590), "move_back"], ["◀", Vector2(112, 545), "move_left"], ["▶", Vector2(218, 545), "move_right"], ["JUMP", Vector2(278, 545), "jump"]]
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
	b.custom_minimum_size = Vector2(145, 44)
	b.pressed.connect(action)
	layer.add_child(b)

func _harvest() -> void:
	var space := player.get_world_3d().direct_space_state
	var from := player.global_position + Vector3(0, 1.4, 0)
	var to := from + -player.global_transform.basis.z * 5.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [player.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		message = "Aim at a tree or rock, then harvest."
	else:
		var collider = hit.get("collider")
		var label := str(collider.name).to_lower() if collider else ""
		if "rock" in label:
			inventory.stone += 1
			message = "Collected 1 stone."
		else:
			inventory.wood += 2
			message = "Collected 2 wood."
	_refresh_ui()

func _eat() -> void:
	if inventory.berries > 0:
		inventory.berries -= 1
		hunger = minf(100.0, hunger + 25.0)
		message = "You ate berries."
	else:
		message = "No berries in your bag."
	_refresh_ui()

func _drink() -> void:
	thirst = minf(100.0, thirst + 30.0)
	message = "Canteen refilled (temporary prototype action)."
	_refresh_ui()

func _craft() -> void:
	if inventory.wood >= 5 and inventory.stone >= 3:
		inventory.wood -= 5
		inventory.stone -= 3
		var fire := OmniLight3D.new()
		fire.light_color = Color(1.0, 0.32, 0.08)
		fire.light_energy = 1.6
		fire.omni_range = 7.0
		fire.position = player.global_position + -player.global_transform.basis.z * 2.0 + Vector3.UP
		add_child(fire)
		message = "Campfire crafted and placed."
	else:
		message = "Campfire requires 5 wood + 3 stone."
	_refresh_ui()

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
	inventory = data.get("inventory", inventory)
	health = float(data.get("health", health))
	hunger = float(data.get("hunger", hunger))
	thirst = float(data.get("thirst", thirst))
	day_clock = float(data.get("day_clock", day_clock))
	var p = data.get("position", [])
	if p.size() == 3:
		player.position = Vector3(float(p[0]), float(p[1]), float(p[2]))

func _refresh_ui() -> void:
	if is_instance_valid(hud):
		hud.text = "ROYAL SURVIVAL 3D\nHP %d | FOOD %d | WATER %d\nWOOD %d | STONE %d | BERRIES %d\n%s" % [int(health), int(hunger), int(thirst), inventory.wood, inventory.stone, inventory.berries, message]
