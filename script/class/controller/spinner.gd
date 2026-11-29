extends ShipController

@export var axis := Vector3.ZERO

func _ready() -> void:
	axis = axis.normalized()
	
	super()

func _get_target_col() -> PackedFloat64Array:
	var torque := axis
	
	torque *= target.mass
	
	return [ 0, 0, 0, torque.x, torque.y, torque.z ]
