extends Node3D
class_name Weapon

const TURRET_GLOW = preload("uid://3pf6suua74bp")

@export var target_range: float = 50.0
@export var pivot_range: float
@export var enable: bool = true
@export var crosshair_count := 0
@export var rpm := 60.0
@export var projectile_scale := 1.0
@export var projectile_mass := 0.1

@onready var pivot: Node3D = $Pivot
@onready var barrel_end: Node3D = $Pivot/BarrelEnd
@onready var pivot_home: Marker3D = $PivotHome
@onready var status: GeometryInstance3D = $Pivot/Status

@onready var local_transform: DoubleTransform

var has_target: bool = false
var target := Vector3.FORWARD
var is_inline := false
var is_ontarget := false

var material: StandardMaterial3D
#var target_ray: RayCast3D

func _ready() -> void:
	material = TURRET_GLOW.duplicate(true)
	status.material_override = material
	
	var parent: Node = get_parent()
	while parent != null and parent is not NormalSpaceBody:
		parent = parent.get_parent()
	if parent is NormalSpaceBody:
		local_transform = DoubleTransform.new()
		local_transform.origin = DoubleVector.from_vec3(parent.to_local(global_position))
		local_transform.basis = DoubleBasis.from_basis(parent.global_basis.inverse() * global_basis)


func _physics_process(delta: float) -> void:
	if enable == false or has_target == false:
		material.emission = Color.WHITE
		return
		
	is_ontarget = true
	
	# To pivot local
	var a := (pivot_home.basis.inverse() * (target - pivot_home.position)).normalized()
	
	var theta := a.angle_to(Vector3.FORWARD)
	
	if theta > pivot_range:
		var perp_axis := Vector3.FORWARD.cross(a)
		if perp_axis.length_squared() < 1e-5:
			perp_axis = Vector3.RIGHT
		a = Vector3.FORWARD.rotated(perp_axis.normalized(), pivot_range)
		is_ontarget = false
		#print("rot too high %s" % theta)
	
	var dir := pivot_home.basis.inverse() * -pivot.basis.z
	var dist := dir.angle_to(a)
	if dist <= delta * 1:
		dir = a
		is_inline = true
	else:
		dir = dir.slerp(a, delta * 1 / dist)
		is_inline = false
		#print("out of line")
	
	pivot.basis = pivot_home.basis * Basis.looking_at(dir)
	
	if is_ontarget == true:
		if target.length() > target_range:
			is_ontarget = false
	#if target.length() > target_range:
		#is_ontarget = false
		#print("out of range")
	#else:
		#target_ray.force_raycast_update()
		#if target_ray.is_colliding():
			#is_ontarget = true
	
	if is_ontarget:
		if is_inline:
			material.emission = Color.GREEN
			#print("saul good man")
		else:
			material.emission = Color.WHITE
	else:
		material.emission = Color.RED
		
	#print("%s %s" % [is_ontarget, is_inline])

var barrelvisbuf := false
