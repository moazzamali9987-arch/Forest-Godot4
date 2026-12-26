extends CharacterBody3D
signal dropped(resource: String, amount: int)

@export var animal_kind := "deer"
@export var move_speed := 2.2
var player: Node3D
var home := Vector3.ZERO
var target := Vector3.ZERO
var think_time := 0.0
var health := 3
var attack_cooldown := 0.0
var animal_model: Node3D
var animation_player: AnimationPlayer
var current_motion := ""
var is_tamed := false
var tame_progress := 0
var tame_required := 3
var mounted_player: CharacterBody3D
var is_mounted := false
var rideable := false

const MODEL_PATHS := {
	"deer": "res://royal_survival/assets/animals/deer.glb",
	"wolf": "res://royal_survival/assets/animals/wolf.glb",
	"boar": "res://royal_survival/assets/animals/boar.glb",
	"bear": "res://royal_survival/assets/animals/bear.glb",
	"fox": "res://royal_survival/assets/animals/fox.glb",
	"rabbit": "res://royal_survival/assets/animals/rabbit.glb",
	"raptor": "res://royal_survival/assets/animals/raptor.glb",
	"triceratops": "res://royal_survival/assets/animals/triceratops.glb",
	"stegosaurus": "res://royal_survival/assets/animals/stegosaurus.glb",
	"rex": "res://royal_survival/assets/animals/rex.glb"
}
const MODEL_SCALES := {"deer": 0.72, "wolf": 0.72, "boar": 1.0, "bear": 1.15, "fox": 0.62, "rabbit": 0.38, "raptor": 0.85, "triceratops": 1.25, "stegosaurus": 1.3, "rex": 1.5}

func _ready() -> void:
	add_to_group("wildlife")
	home = global_position
	rideable = animal_kind in ["raptor", "triceratops", "stegosaurus", "rex"]
	if animal_kind in ["raptor", "triceratops", "stegosaurus", "rex"]:
		tame_required = 4 if animal_kind in ["triceratops", "stegosaurus"] else 5
	_choose_target()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.72 if animal_kind in ["rex", "triceratops", "stegosaurus"] else (0.48 if animal_kind in ["deer", "wolf", "boar", "raptor"] else (0.62 if animal_kind == "bear" else 0.25))
	capsule.height = 2.4 if animal_kind == "rex" else (1.9 if animal_kind in ["triceratops", "stegosaurus"] else (1.45 if animal_kind in ["deer", "wolf", "boar", "raptor"] else (1.8 if animal_kind == "bear" else 0.75)))
	shape.shape = capsule
	shape.position.y = capsule.height * 0.5
	add_child(shape)
	_load_animal_model()
	if animal_model == null:
		_create_fallback_visual()
	_play_motion("idle")

func _load_animal_model() -> void:
	var model_path: String = MODEL_PATHS.get(animal_kind, "")
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("Animal model could not be loaded: " + model_path)
		return
	animal_model = packed.instantiate() as Node3D
	if animal_model == null:
		push_warning("Animal GLB root must be Node3D: " + model_path)
		return
	animal_model.name = "AnimatedAnimalModel"
	animal_model.scale = Vector3.ONE * float(MODEL_SCALES.get(animal_kind, 1.0))
	# The selected GLB models face +Z; the controller faces -Z.
	animal_model.rotation.y = PI
	add_child(animal_model)
	animation_player = _find_animation_player(animal_model)
	if animation_player == null:
		push_warning("No AnimationPlayer found in " + model_path)

func _create_fallback_visual() -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.45
	mesh_instance.mesh = mesh
	mesh_instance.position.y = 0.72
	var mat := StandardMaterial3D.new()
	match animal_kind:
		"wolf": mat.albedo_color = Color(0.32, 0.34, 0.38)
		"boar": mat.albedo_color = Color(0.28, 0.18, 0.12)
		"bear": mat.albedo_color = Color(0.20, 0.12, 0.07)
		"fox": mat.albedo_color = Color(0.72, 0.29, 0.08)
		"rabbit": mat.albedo_color = Color(0.62, 0.54, 0.44)
		"raptor": mat.albedo_color = Color(0.30, 0.42, 0.20)
		"triceratops": mat.albedo_color = Color(0.42, 0.48, 0.30)
		"stegosaurus": mat.albedo_color = Color(0.38, 0.48, 0.30)
		"rex": mat.albedo_color = Color(0.42, 0.32, 0.24)
		_: mat.albedo_color = Color(0.55, 0.38, 0.22)
	mesh_instance.material_override = mat
	mesh_instance.scale = Vector3.ONE * float(MODEL_SCALES.get(animal_kind, 1.0))
	add_child(mesh_instance)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _find_clip(words: Array[String]) -> StringName:
	if animation_player == null:
		return &""
	for clip in animation_player.get_animation_list():
		var candidate := String(clip).to_lower()
		for word in words:
			if candidate.contains(word):
				return StringName(clip)
	return &""

func _play_motion(state: String) -> void:
	if animation_player == null:
		return
	var words: Array[String] = []
	match state:
		"run":
			words = ["run", "gallop", "charge", "walk", "move"]
		"walk":
			words = ["walk", "move", "idle"]
		"attack":
			words = ["attack", "bite", "headbutt", "charge", "head-turn", "idle"]
		"death":
			words = ["death", "die", "dead", "idle"]
		_:
			words = ["idle", "stand", "head-turn"]
	var clip := _find_clip(words)
	if clip == &"" or String(clip) == current_motion:
		return
	current_motion = String(clip)
	animation_player.play(clip)

func _physics_process(delta: float) -> void:
	if is_mounted and is_instance_valid(mounted_player):
		_process_riding(delta)
		return
	if not is_instance_valid(player):
		_play_motion("idle")
		return
	think_time -= delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var distance := global_position.distance_to(player.global_position)
	var fleeing := false
	var attacking := false
	if is_tamed:
		if distance > 5.0:
			target = player.global_position
		elif think_time <= 0.0:
			_choose_target()
	elif animal_kind in ["wolf", "bear", "raptor", "rex"]:
		if distance < (2.6 if animal_kind == "bear" else 1.9):
			velocity.x = 0.0
			velocity.z = 0.0
			attacking = true
			if attack_cooldown <= 0.0 and player.has_method("take_damage"):
				player.take_damage(18.0 if animal_kind == "rex" else (12.0 if animal_kind == "bear" else (9.0 if animal_kind == "raptor" else 7.0)))
				attack_cooldown = 2.2 if animal_kind in ["bear", "rex"] else 1.4
		elif distance < (14.0 if animal_kind == "bear" else 18.0):
			target = player.global_position
		elif think_time <= 0.0:
			_choose_target()
	elif animal_kind in ["boar", "triceratops"] and distance < 2.0:
		attacking = true
		if attack_cooldown <= 0.0 and player.has_method("take_damage"):
			player.take_damage(4.0)
			attack_cooldown = 2.0
		target = global_position + (global_position - player.global_position).normalized() * 7.0
	elif animal_kind in ["deer", "fox", "rabbit", "stegosaurus"] and distance < (11.0 if animal_kind == "deer" else (6.0 if animal_kind == "fox" else 4.5)):
		fleeing = true
		var away := (global_position - player.global_position).normalized()
		target = global_position + away * (14.0 if animal_kind != "rabbit" else 9.0)
		think_time = 1.0
	elif distance < 7.0 and animal_kind not in ["wolf", "bear", "boar"] and animal_kind not in ["deer", "fox", "rabbit"]:
		fleeing = true
		var away := (global_position - player.global_position).normalized()
		target = global_position + away * 14.0
		think_time = 1.0
	elif think_time <= 0.0:
		_choose_target()
	var direction := target - global_position
	direction.y = 0.0
	var moving := direction.length() > 0.8 and not attacking
	if moving:
		direction = direction.normalized()
		velocity.x = direction.x * move_speed * (1.8 if fleeing or animal_kind == "wolf" and distance < 18.0 else 1.0)
		velocity.z = direction.z * move_speed * (1.8 if fleeing or animal_kind == "wolf" and distance < 18.0 else 1.0)
		look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if attacking:
		_play_motion("attack")
	elif moving:
		_play_motion("run" if fleeing or animal_kind == "wolf" and distance < 18.0 else "walk")
	else:
		_play_motion("idle")

func _choose_target() -> void:
	think_time = randf_range(2.0, 5.0)
	var offset := Vector3(randf_range(-9.0, 9.0), 0.0, randf_range(-9.0, 9.0))
	target = home + offset

func take_hit(damage: float = 1.0) -> void:
	health -= int(ceil(damage))
	if health <= 0:
		_play_motion("death")
		var resource := "raw_meat"
		var amount := 5 if animal_kind == "rex" else (4 if animal_kind in ["bear", "triceratops", "stegosaurus"] else (3 if animal_kind in ["boar", "raptor"] else (1 if animal_kind == "rabbit" else 2)))
		dropped.emit(resource, amount)
		if animal_kind not in ["rabbit"]:
			dropped.emit("hide", 3 if animal_kind in ["rex", "bear"] else 1)
		if animation_player and animation_player.is_playing():
			await get_tree().create_timer(1.4).timeout
		queue_free()

func try_tame(food: String) -> String:
	if is_tamed:
		return "This creature is already tamed."
	if not is_instance_valid(player) or global_position.distance_to(player.global_position) > 4.5:
		return "Move closer before feeding this creature."
	var required_food := "raw_meat" if animal_kind in ["wolf", "bear", "fox", "raptor", "rex"] else "berries"
	if food != required_food:
		return "This creature prefers %s." % required_food.replace("_", " ")
	tame_progress += 1
	if tame_progress >= tame_required:
		is_tamed = true
		velocity = Vector3.ZERO
		return "%s is now tamed!" % animal_kind.capitalize()
	return "Taming %s: %d/%d. Feed it again." % [animal_kind, tame_progress, tame_required]

func mount_to(rider: CharacterBody3D) -> bool:
	if not is_tamed or not rideable or is_mounted or not is_instance_valid(rider):
		return false
	mounted_player = rider
	is_mounted = true
	rider.set_physics_process(false)
	rider.reparent(self, true)
	rider.position = Vector3(0.0, 1.65, 0.0)
	rider.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	return true

func dismount() -> void:
	if not is_mounted or not is_instance_valid(mounted_player):
		return
	var rider := mounted_player
	is_mounted = false
	mounted_player = null
	rider.reparent(get_parent(), true)
	rider.global_position = global_position + global_transform.basis.x * 1.4 + Vector3.UP * 0.3
	rider.set_physics_process(true)

func _process_riding(delta: float) -> void:
	var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(move.x, 0.0, move.y)).normalized()
	var speed := 8.0 if animal_kind in ["raptor", "rex"] else 5.5
	if direction.length() > 0.01:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, speed * 2.0)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if is_instance_valid(mounted_player):
		mounted_player.global_position = global_position + Vector3.UP * 1.65
