extends ShipController

const LOWER_BOUND = 0.0
const UPPER_BOUND = 1.0

var intent_z: float = 0.0

var pd_controller := SpringController.new(1.9, 1.65)
var locked_target: Quaternion = Quaternion.IDENTITY

func switch_target(t: int) -> void:
	if target.target_idx != -1:
		Targets.untarget_target(target.target_idx)
	t %= Targets.list.size()
	target.target_idx = t
	Targets.target_target(t)

var was_angular_velocity_low := true
func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("cycle_inc"):
		switch_target(target.target_idx + 1)
	if Input.is_action_just_pressed("cycle_dec"):
		switch_target(target.target_idx - 1)
	
	if Input.is_action_just_pressed("fire"):
		target.start_firing()
	elif Input.is_action_just_released("fire"):
		target.stop_firing()
	#target.is_firing = Input.is_action_pressed("fire")
	
	if Input.is_action_pressed("kill_rotation"):
		if target.angular_velocity.length() < (TAU * 3.0 / 360) and was_angular_velocity_low == false:
			was_angular_velocity_low = true
			locked_target = target.quaternion
	else:
		was_angular_velocity_low = false
	
	intent_z = Input.get_axis("throttle_decrease", "throttle_increase")
	intent_z *= delta * 2
	for t in target.thrusters:
		t.throttle = clampf(t.throttle + intent_z , 0, 1)
	
	super(delta)
	
	update_globals()

func _get_target_col() -> PackedFloat64Array:
	var linear_intent := Vector3.ZERO
	var rotation_intent := Vector3.ZERO
	
	rotation_intent.x += Input.get_axis("pitch_down", "pitch_up")
	rotation_intent.y += Input.get_axis("yaw_right", "yaw_left")
	rotation_intent.z += Input.get_axis("roll_cw", "roll_acw")
	
	if Input.is_action_just_pressed("sas"):
		locked_target = target.quaternion
	
	if Input.is_action_pressed("sas") or Input.is_action_pressed("kill_rotation"):
		var error := Util.attitude_error(target.quaternion, locked_target)

		#var alpha_cmd := - k_d * (target.quaternion.inverse() * target.angular_velocity)
		var local_angular_velocity := target.quaternion.inverse() * target.angular_velocity
		var alpha_cmd: Vector3
		# only include error relative to locked when on sas or near to zero rotation, else just act on current angular_velocity
		if Input.is_action_pressed("sas") or target.angular_velocity.length() < (TAU * 3.0 / 360):
			alpha_cmd = pd_controller.pd_activation(error, -local_angular_velocity)
		else:
			alpha_cmd = pd_controller.pd_activation(Vector3.ZERO, -local_angular_velocity)
		
		rotation_intent += alpha_cmd
	
	
	rotation_intent *= target.mass
	linear_intent *= target.mass
	
	
	return [linear_intent.x, linear_intent.y, linear_intent.z, rotation_intent.x, rotation_intent.y, rotation_intent.z]

func update_globals() -> void:
	Globals.ship_linear_velocity = target.linear_velocity
	Globals.ship_angular_velocity = target.angular_velocity
	Globals.rcs_activation = activation
	Globals.thruster_throttle = target.thrusters[0].throttle
	Globals.current_target.push(Targets.list[0], get_physics_process_delta_time())


func edit_rcs_row(idx: int, new: PackedFloat64Array) -> void:
	assert(new.size() == 6)
	bvls_context.A[idx] = new
