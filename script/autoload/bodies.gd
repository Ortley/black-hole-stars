extends Node

var pts := PackedFloat64Array()
var count: int = 1024
var alloc_count: int = 0
var mask := PackedInt64Array()
var acc := PackedFloat64Array()

func _ready() -> void:
	pts.resize(3 * count)
	pts.fill(0.0)
	mask.resize(count / 64)
	mask.fill(0)
	
	acc.resize(3)
	acc.fill(0.0)
	
	add_point(1,1,1)
	add_point(2,2,2)

func is_free(n: int) -> bool:
	return not ( mask[n / 64] & (1 << n % 64) )

func grow() -> void:
	count = count + count >> 3 # count = count * 1.125
	
	pts.resize(3 * count)
	mask.resize(count / 64)

func get_first_free() -> int:
	if alloc_count == count:
		grow()
		return alloc_count + 1
	for i in mask.size():
		if mask[i] != 0x7fffffffffffffff:
			var m := 0
			while (mask[i] & (1 << m)):
				m += 1
			return i * 64 + m
	return -1

func alloc_point() -> int:
	var n := get_first_free()
	assert(is_free(n))
	_toggle_point(n)
	alloc_count += 1
	return n
func free_point(n: int) -> void:
	assert(!is_free(n))
	_toggle_point(n)
	alloc_count -= 1

func _toggle_point(n: int) -> void:
	mask[n / 64] ^= 1 << n % 64

func add_point(x: float, y: float, z: float) -> int:
	var n := alloc_point()
	set_point(n, x, y, z)
	return n

func get_point_arr(n: int) -> PackedFloat64Array:
	assert(!is_free(n))
	return [ pts[n + 0], pts[n + 1], pts[n + 2] ]
func get_point_vec(n: int) -> Vector3:
	assert(!is_free(n))
	return Vector3( pts[n + 0], pts[n + 1], pts[n + 2] )
func set_point(n: int, x: float, y: float, z: float) -> void:
	assert(!is_free(n))
	pts[n + 0] = x
	pts[n + 1] = y
	pts[n + 2] = z

func acc_lda(n: int) -> void:
	assert(!is_free(n))
	acc[0] = pts[n + 0]
	acc[1] = pts[n + 1]
	acc[2] = pts[n + 2]
func acc_add(n: int) -> void:
	assert(!is_free(n))
	acc[0] += pts[n + 0]
	acc[1] += pts[n + 1]
	acc[2] += pts[n + 2]
func acc_sub(n: int) -> void:
	assert(!is_free(n))
	acc[0] -= pts[n + 0]
	acc[1] -= pts[n + 1]
	acc[2] -= pts[n + 2]
func acc_mul(n: int) -> void:
	assert(!is_free(n))
	acc[0] *= pts[n + 0]
	acc[1] *= pts[n + 1]
	acc[2] *= pts[n + 2]
func acc_div(n: int) -> void:
	assert(!is_free(n))
	acc[0] /= pts[n + 0]
	acc[1] /= pts[n + 1]
	acc[2] /= pts[n + 2]
func acc_str(n: int) -> void:
	assert(!is_free(n))
	pts[n + 0] = acc[0]
	pts[n + 1] = acc[1]
	pts[n + 2] = acc[2]
