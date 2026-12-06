extends ShipController

var pd_controller := SpringController.new(1.9, 1.65)

func _ready() -> void:
	target.target_idx = 0
	
	super()
	
	await get_tree().create_timer(0.3).timeout
	target.start_firing()

func _get_target_col() -> PackedFloat64Array:
	var relative_target := DoubleVector.from_vec3(
		target.global_basis.inverse() * 
		Targets.list[target.target_idx].sub(target.real_transform.origin).to_vec3()
		)
	
	var weapon_relative: Array[DoubleVector] = []
	weapon_relative.resize(target.weapons.size())
	for i in target.weapons.size():
		weapon_relative[i] = relative_target.sub(target.real_transform.origin)
	
	
	# rotation R
	# p -> Rp
	# u -> Ru
	# straight line from p to t
	# t  = Rp + k * Ru = R( p + ku ) = Rv
	# v = p + ku
	# t = Rv
	# rotation doesnt affect length therefore
	# |t| = |v| = |p + ku|
	# (t.t) = (v.v)
	#       (v.v) = (p+ku) . (p+ku)
	#             = p.p + 2k * p.u + kk * u.u
	# |t|2 = |v|2 = p.p + 2 (p.u) * k + kk
	# k^2 + 2k (p.u) + (|p|2 - |t|2) = 0
	# k = -2p.u pm sqrt((2p.u)2 - 4(|p|2 - |t|2)) / 2
	#   = -2p.u pm sqrt(4(p.u)^2 - 4(|p|2 - |t|2)) / 2
	# k = -p.u pm sqrt((p.u)2 - |p|2 + |t|2) yay oh wow ayy
	# 
	# 
	# t = R(p + ku)
	
	var p := target.weapons[1].local_transform.origin
	var u := target.weapons[1].local_transform.basis.y.scale(-1.0)
	var t := relative_target
	
	var pu := p.dot(u)
	var k := -pu + sqrt(pu * pu - p.dot(p) + t.dot(t) )
	
	var R := (Quaternion(p.add(u.scale(k)).to_vec3().normalized(), t.to_vec3().normalized()))
	
	var r = R.get_euler()
	
	var local_angular_velocity := target.global_basis.inverse() * target.angular_velocity
	
	
	var torque: Vector3 = -pd_controller.pd_activation(r, local_angular_velocity)
	
	torque *= target.mass
	
	return [ 0, 0, 0, torque.x, torque.y, torque.z]
