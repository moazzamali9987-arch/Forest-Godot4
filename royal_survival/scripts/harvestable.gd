extends StaticBody3D
signal harvested(resource: String, amount: int)

@export_enum("wood", "stone", "fiber", "berries") var resource_type := "wood"
@export_range(1, 20) var hits_required := 3
@export_range(1, 20) var yield_amount := 3
var hits_left := 3

func _ready() -> void:
	add_to_group("harvestable")
	hits_left = hits_required

func take_hit(tool_power: int = 1) -> void:
	hits_left -= maxi(1, tool_power)
	if hits_left <= 0:
		harvested.emit(resource_type, yield_amount)
		queue_free()
