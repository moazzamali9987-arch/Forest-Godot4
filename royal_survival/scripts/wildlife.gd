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
var mesh_instance: MeshInstance3D

func _ready() -> void:
	add_to_group("wildlife")
	home = global_position
	_choose_target()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.45
	shape.shape = capsule
	shape.position.y = 0.72
	add_child(shape)
	mesh_instance = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.45
	mesh_instance.mesh = mesh
	mesh_instance.position.y = 0.72
	var mat := StandardMaterial3D.new()
	match animal_kind:
		"wolf": mat.albedo_color = Color(0.32, 0.34, 0.38)
		"boar": mat.albedo_color = Color(0.28, 0.18, 0.12)
		_: mat.albedo_color = Color(0.55, 0.38, 0.22)
	mesh_instance.material_override = mat
	add_child(mesh_instance)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	think_time -= delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var distance := global_position.distance_to(player.global_position)
	if animal_kind == "wolf":
		if distance < 1.9:
			velocity.x = 0.0
			velocity.z = 0.0
			if attack_cooldown <= 0.0 and player.has_method("take_damage"):
				player.take_damage(7.0)
				attack_cooldown = 1.4
		elif distance < 18.0:
			target = player.global_position
		elif think_time <= 0.0:
			_choose_target()
	elif animal_kind == "boar" and distance < 2.0:
		if attack_cooldown <= 0.0 and player.has_method("take_damage"):
			player.take_damage(4.0)
			attack_cooldown = 2.0
		target = global_position + (global_position - player.global_position).normalized() * 7.0
	elif distance < (11.0 if animal_kind == "deer" else 7.0):
		var away := (global_position - player.global_position).normalized()
		target = global_position + away * 14.0
		think_time = 1.0
	elif think_time <= 0.0:
		_choose_target()
	var direction := target - global_position
	direction.y = 0.0
	if direction.length() > 0.8:
		direction = direction.normalized()
		velocity.x = direction.x * move_speed * (1.8 if distance < 6.0 else 1.0)
		velocity.z = direction.z * move_speed * (1.8 if distance < 6.0 else 1.0)
		look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func _choose_target() -> void:
	think_time = randf_range(2.0, 5.0)
	var offset := Vector3(randf_range(-9.0, 9.0), 0.0, randf_range(-9.0, 9.0))
	target = home + offset

func take_hit() -> void:
	health -= 1
	if health <= 0:
		var resource := "raw_meat"
		var amount := 2 if animal_kind == "boar" else 1
		dropped.emit(resource, amount)
		dropped.emit("hide", 1)
		queue_free()
