extends Node
class_name Util


static func pf64_add(x: PackedFloat64Array, rhs: PackedFloat64Array) -> void:
	for i in mini(x.size(), rhs.size()):
		x[i] += rhs[i]
static func pf64_sub(x: PackedFloat64Array, rhs: PackedFloat64Array) -> void:
	for i in mini(x.size(), rhs.size()):
		x[i] -= rhs[i]
static func pf64_mul(x: PackedFloat64Array, rhs: PackedFloat64Array) -> void:
	for i in mini(x.size(), rhs.size()):
		x[i] *= rhs[i]

static func pf64(len: int, fill: float) -> PackedFloat64Array:
	var x := PackedFloat64Array()
	x.resize(len)
	x.fill(fill)
	return x


static func build_rcs_bvls_context(rcs: Array[RCS], l: float = 0.0, u: float = 1.0) -> BVLS.Context:
	return BVLS.Context.new(build_rcs_matrix(rcs), pf64(rcs.size(), l), pf64(rcs.size(), u))

static func build_rcs_matrix(rcs: Array[RCS]):
	var rcs_matrix: Array[PackedFloat64Array]
	
	for rc in rcs:
		if rc.enabled == false: 
			rcs_matrix.append([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
			continue
		rcs_matrix.append(get_rcs_wrench(rc))
	
	return rcs_matrix

static func get_rcs_wrench(rcs: RCS) -> PackedFloat64Array:
	var force := rcs.local_transform.basis.z.snappedf(1e-5).scale(rcs.magnitude)
	var offset := rcs.local_transform.origin.snappedf(1e-5)
	
	return DoubleVector.get_wrench(force, offset)

static func attitude_error(q: Quaternion, t: Quaternion) -> Vector3:
	var error := q.inverse() * t # target orientation relative to current orientation
	if error.w < 0.0: # like 330deg -> -30deg
		error = Quaternion(-error.x, -error.y, -error.z, -error.w)
	var v := Vector3(error.x,error.y, error.z) # axis
	var s := v.length()
	if s < 1e-9: # angle / s is janky on near-zero s atan2
		return 2.0 * v
	# https://en.wikipedia.org/wiki/Quaternions_and_spatial_rotation
	var angle := 2.0 * atan2(s, error.w)
	return v * (angle / s)
