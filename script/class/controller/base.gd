extends Node
class_name ShipController

@export var target: Ship
var activation: PackedFloat64Array = []
var applied: PackedFloat64Array = []
var target_col: PackedFloat64Array = []
var bvls_context: BVLS.Context

var active := false

func _ready() -> void:
	print(target)
	bvls_context = Util.build_rcs_bvls_context(target.rcs)
	active = true

func _physics_process(delta: float) -> void:
	if active == false: return 
	target_col = _get_target_col()
	activation = BVLS.solve_bvls2(bvls_context, target_col)
	applied = __apply_activation()

func __apply_activation() -> PackedFloat64Array:
	applied.fill(0.0)
	for i in target.rcs.size():
		if activation[i] > 0.5:
			target.rcs[i].active = true
			Util.pf64_add(applied, bvls_context.A[i])
		else:
			target.rcs[i].active = false
	return applied

func _get_target_col() -> PackedFloat64Array:
	assert(false, "_get_target_col not implemented!")
	return PackedFloat64Array([])
