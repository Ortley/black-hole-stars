extends ShipPart
class_name RCS

@export var magnitude := 0.0
@export var usage := 0.0
@export var enabled := true
@export var throttle := 0.0

@onready var exhaust: Node3D = $"Exhaust"
@onready var gas_2: CSGCylinder3D = $Exhaust/Gas2
@onready var noise: FastNoiseLite = FastNoiseLite.new()

var active := false
var offset := randi()

func _ready() -> void:
	noise.seed = randi()

func _process(_delta: float) -> void:
	#if !exhaust: return
	exhaust.visible = active
	if enabled == false: return
	exhaust.scale.x = 1 + noise.get_noise_1d(Time.get_ticks_msec() / 25.0) / 50
	exhaust.scale.y = 1 + noise.get_noise_1d((500 + Time.get_ticks_msec()) / 25.0) / 5
	exhaust.scale.z = 1 + noise.get_noise_1d((750 + Time.get_ticks_msec()) / 25.0) / 5 + 0.025 * sin(offset + Time.get_ticks_msec() / 100.0)
	
	gas_2.scale = Vector3.ONE * (1 + noise.get_noise_1d((879 + Time.get_ticks_msec()) / 25.0) / 5)
	
	exhaust.rotation.x = (noise.get_noise_1d((1350 + Time.get_ticks_msec()) / 25.0) - 0) / 50
	exhaust.rotation.y = (noise.get_noise_1d((1600 + Time.get_ticks_msec()) / 25.0) - 0) / 50
	exhaust.rotation.z = (noise.get_noise_1d((1900 + Time.get_ticks_msec()) / 25.0) - 0) / 50
