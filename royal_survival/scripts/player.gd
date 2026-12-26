extends CharacterBody3D

signal health_lost(amount: float)
signal animation_action_requested(action: String)

@export var walk_speed := 4.2
@export var sprint_speed := 6.8
@export var crouch_speed := 2.0
@export var jump_velocity := 4.5
@export var look_sensitivity := 0.004
@export var model_path := "res://royal_survival/assets/player/survivor.glb"
@export var model_scale := 1.0
@export var model_yaw_degrees := 180.0
@export var model_y_offset := 0.0

var gravity := 18.0
var pitch := 0.0
var yaw := 0.0
var third_person := true
var pivot: Node3D
var camera: Camera3D
var visual_root: Node3D
var character_model: Node3D
var animation_player: AnimationPlayer
var current_animation := ""
var was_on_floor := true
var sprinting := false
var crouching := false
var model_loaded := false
var action_lock_remaining := 0.0

func _ready() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back", "jump", "sprint", "crouch"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_bind_key("move_forward", KEY_W)
	_bind_key("move_back", KEY_S)
	_bind_key("move_left", KEY_A)
	_bind_key("move_right", KEY_D)
	_bind_key("jump", KEY_SPACE)
	_bind_key("sprint", KEY_SHIFT)
	_bind_key("crouch", KEY_CTRL)
	_create_physics_body()
	_create_visual_root()
	_load_humanoid()
	_create_camera()
	_apply_camera()
	was_on_floor = is_on_floor()

func _create_physics_body() -> void:
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

func _create_visual_root() -> void:
	visual_root = Node3D.new()
	visual_root.name = "VisualRoot"
	visual_root.position.y = model_y_offset
	visual_root.rotation_degrees.y = model_yaw_degrees
	visual_root.scale = Vector3.ONE * model_scale
	add_child(visual_root)

func _load_humanoid() -> void:
	if ResourceLoader.exists(model_path):
		var packed := load(model_path) as PackedScene
		if packed:
			character_model = packed.instantiate() as Node3D
			if character_model:
				character_model.name = "SurvivorModel"
				visual_root.add_child(character_model)
				animation_player = _find_animation_player(character_model)
				model_loaded = true
				if animation_player == null:
					push_warning("survivor.glb imported but contains no AnimationPlayer.")
	if not model_loaded:
		_create_fallback_visual()
		push_warning("Rigged player missing. Add survivor.glb to royal_survival/assets/player/.")

func _create_fallback_visual() -> void:
	var body := MeshInstance3D.new()
	body.name = "TemporaryPlayerCapsule"
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.38
	mesh.height = 1.8
	body.mesh = mesh
	body.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.24, 0.48)
	body.material_override = material
	visual_root.add_child(body)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _bind_key(action: String, keycode: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action, ev)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		yaw -= event.relative.x * look_sensitivity
		pitch = clampf(pitch - event.relative.y * look_sensitivity, -1.2, 1.2)
		rotation.y = yaw
		pivot.rotation.x = pitch
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * look_sensitivity
		pitch = clampf(pitch - event.relative.y * look_sensitivity, -1.2, 1.2)
		rotation.y = yaw
		pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
	sprinting = Input.is_action_pressed("sprint") and not crouching
	crouching = Input.is_action_pressed("crouch")
	var speed := crouch_speed if crouching else (sprint_speed if sprinting else walk_speed)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump") and not crouching:
		velocity.y = jump_velocity
	var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(move.x, 0, move.y)).normalized()
	if direction.length() > 0.01:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(-direction.x, -direction.z), delta * 8.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, speed * 2.0)
	move_and_slide()
	if action_lock_remaining > 0.0:
		action_lock_remaining = maxf(0.0, action_lock_remaining - delta)
	else:
		_update_animation(move.length() > 0.1)
	was_on_floor = is_on_floor()

func _update_animation(has_move_input: bool) -> void:
	if animation_player == null:
		return
	var state := "idle"
	if not is_on_floor():
		state = "jump" if velocity.y > 0.15 else "fall"
	elif crouching:
		state = "crouch_walk" if has_move_input else "crouch_idle"
	elif has_move_input:
		state = "run" if sprinting else "walk"
	if not was_on_floor and is_on_floor():
		var land_clip := _find_clip(["land", "landing"])
		if land_clip != "":
			_play_clip(land_clip)
			return
	var keywords: Array[String] = []
	match state:
		"walk": keywords = ["walk", "walking", "locomotion"]
		"run": keywords = ["sprint", "run", "running"]
		"jump": keywords = ["jump", "takeoff"]
		"fall": keywords = ["fall", "air", "loop"]
		"crouch_idle": keywords = ["crouch_idle", "crouch", "idle"]
		"crouch_walk": keywords = ["crouch_walk", "crouch", "walk"]
		_: keywords = ["idle", "standing", "stand"]
	var clip := _find_clip(keywords)
	if clip == "":
		clip = _find_clip(["idle", "stand"])
	if clip != "":
		_play_clip(clip)

func _find_clip(keywords: Array[String]) -> String:
	if animation_player == null:
		return ""
	for clip_name in animation_player.get_animation_list():
		var candidate := String(clip_name).to_lower()
		for keyword in keywords:
			if candidate.contains(keyword):
				return String(clip_name)
	return ""

func _play_clip(clip_name: String) -> void:
	if animation_player == null or clip_name == current_animation:
		return
	current_animation = clip_name
	animation_player.play(clip_name)

func play_action(action: String) -> void:
	animation_action_requested.emit(action)
	if animation_player == null:
		return
	var clip := _find_clip([action.to_lower()])
	if clip != "":
		action_lock_remaining = 0.65
		_play_clip(clip)

func toggle_camera() -> void:
	third_person = not third_person
	_apply_camera()

func _create_camera() -> void:
	pivot = Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position.y = 1.55
	add_child(pivot)
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0, 0.25, 4.2)
	camera.current = true
	pivot.add_child(camera)

func _apply_camera() -> void:
	if is_instance_valid(camera):
		camera.position = Vector3(0, 0.25, 4.2) if third_person else Vector3.ZERO
	if is_instance_valid(visual_root):
		visual_root.visible = third_person

func take_damage(amount: float) -> void:
	health_lost.emit(amount)
	play_action("hit")
