extends RigidBody3D
class_name NormalSpaceBody

@export var scaled_clone: Node3D

@onready var real_transform: DoubleTransform = DoubleTransform.from_transform(global_transform)
var prev: Vector3

var targets: Array[Target] = []
var target_idxs: Array[int] = []

func _ready() -> void:
	can_sleep = false
	add_to_group("space_bodies")
	for child in find_children("*", "", true, true):
		self._register_child(child)
	
	self.hit.connect(func ():
		queue_free())

func _register_child(child: Node):
	if child is ShipPart:
		var local_transform := DoubleTransform.new()
		local_transform.origin = DoubleVector.from_vec3(to_local(child.global_position))
		local_transform.basis = DoubleBasis.from_basis(global_basis.inverse() * child.global_basis)
		
		child.local_transform = local_transform
	if child is Target:
		child.real_pos = DoubleVector.new(
			child.global_position.x - global_position.x + real_transform.origin.x,
			child.global_position.y - global_position.y + real_transform.origin.y,
			child.global_position.z - global_position.z + real_transform.origin.z
		)
		
		target_idxs.append(Targets.add_target(child))
		targets.append(child)

signal hit

func _process(delta: float) -> void:
	for i in targets.size():
		targets[i].real_pos.x = targets[i].global_position.x - global_position.x + real_transform.origin.x
		targets[i].real_pos.y = targets[i].global_position.y - global_position.y + real_transform.origin.y
		targets[i].real_pos.z = targets[i].global_position.z - global_position.z + real_transform.origin.z


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	real_transform.origin.x += state.transform.origin.x - prev.x
	real_transform.origin.y += state.transform.origin.y - prev.y
	real_transform.origin.z += state.transform.origin.z - prev.z
	prev = state.transform.origin

func _exit_tree() -> void:
	for t in target_idxs:
		Targets.free_target(t)
