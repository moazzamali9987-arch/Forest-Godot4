extends Node3D

enum Weather { CLEAR, RAIN, FOG }

var current_weather: Weather = Weather.CLEAR
var weather_timer := 180.0
var rain_particles: GPUParticles3D
var world_environment: WorldEnvironment
var environment_copy: Environment
var follow_target: Node3D

func configure(world_root: Node, target: Node3D) -> void:
	follow_target = target
	world_environment = _find_world_environment(world_root)
	if is_instance_valid(world_environment) and world_environment.environment:
		environment_copy = world_environment.environment.duplicate(true)
		world_environment.environment = environment_copy
	_create_rain()
	_set_weather(Weather.CLEAR)

func _process(delta: float) -> void:
	weather_timer -= delta
	if weather_timer <= 0.0:
		var next_weather := randi_range(0, 2) as Weather
		_set_weather(next_weather)
		weather_timer = randf_range(180.0, 360.0)
	if is_instance_valid(rain_particles) and is_instance_valid(follow_target):
		rain_particles.global_position = follow_target.global_position + Vector3(0, 7, 0)

func _create_rain() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "MobileRain"
	rain_particles.amount = 120
	rain_particles.lifetime = 1.3
	rain_particles.emitting = false
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0, -1, 0)
	process.gravity = Vector3(0, -18, 0)
	process.initial_velocity_min = 13.0
	process.initial_velocity_max = 18.0
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(18, 7, 18)
	rain_particles.process_material = process
	var streak := QuadMesh.new()
	streak.size = Vector2(0.025, 0.55)
	var streak_material := StandardMaterial3D.new()
	streak_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	streak_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	streak_material.albedo_color = Color(0.65, 0.78, 1.0, 0.55)
	streak.material = streak_material
	rain_particles.draw_pass_1 = streak
	add_child(rain_particles)

func _set_weather(next_weather: Weather) -> void:
	current_weather = next_weather
	if is_instance_valid(rain_particles):
		rain_particles.emitting = current_weather == Weather.RAIN
	if is_instance_valid(environment_copy):
		environment_copy.fog_enabled = current_weather == Weather.FOG
		environment_copy.fog_density = 0.018 if current_weather == Weather.FOG else 0.0

func get_weather_name() -> String:
	match current_weather:
		Weather.RAIN: return "RAIN"
		Weather.FOG: return "FOG"
		_: return "CLEAR"

func _find_world_environment(node: Node) -> WorldEnvironment:
	if node is WorldEnvironment:
		return node
	for child in node.get_children():
		var found := _find_world_environment(child)
		if found:
			return found
	return null
