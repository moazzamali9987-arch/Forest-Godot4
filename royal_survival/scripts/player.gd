extends CharacterBody3D

signal health_lost(amount: float)

@export var walk_speed := 5.0
@export var jump_velocity := 4.5
@export var look_sensitivity := 0.004
var gravity := 18.0
var pitch := 0.0
var yaw := 0.0
var third_person := true
var pivot: Node3D
var camera: Camera3D
var model: MeshInstance3D

func _ready() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back", "jump"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_bind_key("move_forward", KEY_W)
	_bind_key("move_back", KEY_S)
	_bind_key("move_left", KEY_A)
	_bind_key("move_right", KEY_D)
	_bind_key("jump", KEY_SPACE)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	model = MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.38
	body_mesh.height = 1.8
	model.mesh = body_mesh
	model.position.y = 0.9
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.12, 0.24, 0.48)
	model.material_override = body_mat
	add_child(model)
	pivot = Node3D.new()
	pivot.position.y = 1.55
	add_child(pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.25, 4.2)
	camera.current = true
	pivot.add_child(camera)
	_apply_camera()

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
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (global_transform.basis * Vector3(move.x, 0, move.y)).normalized()
	if dir.length() > 0.01:
		velocity.x = dir.x * walk_speed
		velocity.z = dir.z * walk_speed
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), delta * 8.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed)
	move_and_slide()

func toggle_camera() -> void:
	third_person = not third_person
	_apply_camera()

func _apply_camera() -> void:
	if is_instance_valid(camera):
		camera.position = Vector3(0, 0.25, 4.2) if third_person else Vector3.ZERO
		model.visible = third_person

func take_damage(amount: float) -> void:
	health_lost.emit(amount)
