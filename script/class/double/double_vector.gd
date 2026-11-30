extends RefCounted
class_name DoubleVector

var x: float
var y: float
var z: float

@warning_ignore("shadowed_variable")
func _init(x: float = 0, y: float = 0, z: float = 0) -> void:
	self.x = x;
	self.y = y;
	self.z = z;

func add(rhs: DoubleVector) -> DoubleVector:
	return DoubleVector.new(
			self.x + rhs.x, 
			self.y + rhs.y,
			self.z + rhs.z
		)

func sub(rhs: DoubleVector) -> DoubleVector:
	return DoubleVector.new(
			self.x - rhs.x, 
			self.y - rhs.y,
			self.z - rhs.z
		)

static func from_vec3(v: Vector3) -> DoubleVector:
	return DoubleVector.new(v.x, v.y, v.z)

func duplicate() -> DoubleVector:
	return DoubleVector.new(x, y, z)

func copy_from(from: DoubleVector) -> void:
	x = from.x
	y = from.y
	z = from.z

func to_vec3() -> Vector3:
	return Vector3(x, y, z)

func length() -> float:
	return sqrt(self.x * self.x + self.y * self.y + self.z * self.z)

func length_squared() -> float:
	return self.x * self.x + self.y * self.y + self.z * self.z

func distance(to: DoubleVector) -> float:
	var diff = DoubleVector.new(to.x - self.x, to.y - self.y, to.z - self.z)
	return diff.length()

func distance_squared(to: DoubleVector) -> float:
	var diff = DoubleVector.new(to.x - self.x, to.y - self.y, to.z - self.z)
	return diff.length_squared()


func dot(rhs: DoubleVector) -> float:
	return x * rhs.x + y * rhs.y + z * rhs.z

func cross(rhs: DoubleVector) -> DoubleVector:
	return DoubleVector.new(y * rhs.z - z * rhs.y,
							z * rhs.x - x * rhs.z,
							x * rhs.y - y * rhs.x)

func mul(rhs: DoubleVector) -> DoubleVector:
	return DoubleVector.new(x * rhs.x, y * rhs.y, z * rhs.z)

func divf(rhs: float) -> DoubleVector:
	return DoubleVector.new(x / rhs, y / rhs, z / rhs)

func scale(rhs: float) -> DoubleVector:
	return DoubleVector.new(x * rhs, y * rhs, z * rhs)

func snappedf(step: float) -> DoubleVector:
	return DoubleVector.new(snappedf(x, step), snappedf(y, step), snappedf(z, step))

func _to_string() -> String:
	return "(%s, %s, %s)" % [x,y,z]


static func get_wrench(force: DoubleVector, offset: DoubleVector) -> PackedFloat64Array:
	var torque := offset.cross(force)
	
	return [
		(force.x), (force.y), (force.z), 
		(torque.x), (torque.y), (torque.z)
	]

func normalized() -> DoubleVector:
	var l := self.length()
	return DoubleVector.new(x / l, y / l, z / l)
