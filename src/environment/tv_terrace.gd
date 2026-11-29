extends StaticBody3D

const MIN_ZAP = 0.3
const MAX_ZAP = 1.0

@onready var tv_meshes: Array[MeshInstance3D] = [%TVMesh, %TVMesh2]

var zap_timers: Array[Timer]

func zap(index: int) -> void:
	const screen_surface: int = 1
	var random_color: Color = [Color.RED, Color.BLUE, Color.PURPLE, Color.WHITE, Color.GREEN].pick_random()
	(tv_meshes[index].get_active_material(screen_surface) as StandardMaterial3D).albedo_color = random_color
	zap_timers[index].start(randf_range(MIN_ZAP, MAX_ZAP))

func _ready() -> void:
	for i in range(2):
		var zt: Timer = Timer.new()
		zap_timers.append(zt)
		add_child(zt)
		zt.timeout.connect(func(): zap(i))
		zap(i)
	
	
