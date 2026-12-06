extends Node

const TARGET_OVERLAY = preload("uid://ckx0k8s8jfuhl")
const TARGETTED_OVERLAY = preload("uid://1ul7klci3fpu")
const ONTARGET_OVERLAY = preload("uid://cgfk2ouwi3w0y")

var list: Array[DoubleVector] = []
var mask: Array[bool] = []
var visible: Array[bool] = []
var lane: PackedInt64Array = []
var ontarget: Array[bool] = []

var free_count: int = 0
var lowest_free: int = 0
var highest_free: int = 0

var untargetted_mm: MultiMeshInstance3D
var targetted_mm: MultiMeshInstance3D
var ontarget_mm: MultiMeshInstance3D

func _create_mm(material_override: Material) -> MultiMeshInstance3D:
	var mm = MultiMeshInstance3D.new()
	add_child(mm)
	mm.owner = self
	mm.layers = 8
	
	mm.multimesh = MultiMesh.new()
	mm.multimesh.mesh = QuadMesh.new()
	mm.multimesh.mesh.size = Vector2(0.05, 0.05)
	
	mm.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	
	mm.multimesh.custom_aabb = AABB(Vector3.ZERO, Vector3.ONE * INF)
	
	mm.material_override = material_override
	
	return mm


func _ready() -> void:
	untargetted_mm = _create_mm(TARGET_OVERLAY)
	targetted_mm = _create_mm(TARGETTED_OVERLAY)
	ontarget_mm = _create_mm(ONTARGET_OVERLAY)

func _physics_process(delta: float) -> void:
	#print(lane)
	#print(ontarget)
	#print(mask)
	
	var offset := 0
	var ontarget_count := 0
	var targetted_count := 0
	var untargetted_count := 0
	var origin := Globals.origin.to_vec3()
	for i in list.size():
		if mask[i] == false or visible[i] == false:
			continue
		#untargetted_mm.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, list[i].to_vec3()))
		if ontarget[i] == true:
			ontarget_mm.multimesh.set_instance_transform(ontarget_count, Transform3D(Basis.IDENTITY, list[i].to_vec3() - origin))
			#print(list[i].get_instance_id())
			ontarget_count += 1
		elif ontarget[i]:
			targetted_mm.multimesh.set_instance_transform(targetted_count, Transform3D(Basis.IDENTITY, list[i].to_vec3() - origin))
			targetted_count += 1
		else:# lane[i] == 0:
			untargetted_mm.multimesh.set_instance_transform(untargetted_count, Transform3D(Basis.IDENTITY, list[i].to_vec3() - origin))
			untargetted_count += 1
	
	ontarget_mm.multimesh.visible_instance_count = ontarget_count
	untargetted_mm.multimesh.visible_instance_count = untargetted_count
	targetted_mm.multimesh.visible_instance_count = targetted_count
	

func target_target(t: int) -> void:
	lane[t] += 1

func untarget_target(t: int) -> void:
	lane[t] -= 1
	ontarget[t] = false

func add_target(t: Target) -> int:
	var idx := -1
	if free_count == 0:
		list.append(t.real_pos)
		mask.append(true)
		visible.append(t.visible2)
		lane.append(0)
		ontarget.append(false)
		untargetted_mm.multimesh.instance_count = list.size()
		targetted_mm.multimesh.instance_count = list.size()
		ontarget_mm.multimesh.instance_count = list.size()
		idx = list.size() - 1
	else:
		idx = mask.find(false, lowest_free)
		list[idx] = t.real_pos
		mask[idx] = true
		visible[idx] = true
		lane[idx] = 0
		ontarget[idx] = false
		
		free_count -= 1
		lowest_free = idx
		highest_free = max(lowest_free, highest_free)
	
	return idx

func is_target_live(i: int) -> bool:
	return mask[i] if 0 <= i and i < len(mask) else false

func free_target(i: int) -> void:
	assert(0 <= i and i < len(mask))
	
	mask[i] = false
	
	lowest_free = min(lowest_free, i)
	highest_free = max(highest_free, i)
	free_count += 1
