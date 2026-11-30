extends ShipController

var pd_controller := SpringController.new(1.9, 3)

func _ready() -> void:
	target.target_idx = 1
	
	super()

func _get_target_col() -> PackedFloat64Array:
	var relative_target := DoubleVector.from_vec3(
		target.global_basis.inverse() * 
		Targets.list[target.target_idx].sub(target.real_trans.origin).to_vec3()
		)
	
	var weapon_relative: Array[DoubleVector] = []
	weapon_relative.resize(target.weapons.size())
	for i in target.weapons.size():
		weapon_relative[i] = relative_target.sub(target.weapons[i].local_transform.origin)
	
	var min_i := 1
	
	var axis := target.weapons[min_i].local_transform.basis.y.cross(weapon_relative[min_i].normalized())
	var angle := asin(axis.length())
	if angle < 1e-5:
		axis = target.weapons[min_i].local_transform.basis.x
	axis = axis.normalized()
	
	var local_angular_velocity = target.quaternion.inverse() * target.angular_velocity
	var act := pd_controller.pd_activation(angle, local_angular_velocity.length() * local_angular_velocity.normalized().dot(axis.to_vec3())) as float
	
	var torque := axis.to_vec3() * act
	
	torque *= target.mass
	
	return [ 0, 0, 0, torque.x, torque.y, torque.z]
