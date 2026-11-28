extends StaticBody3D

@onready var plant_meshes = [%PlantMesh, %PlantMesh_001, %PlantMesh_002, %PlantMesh_003, %PlantMesh_004]

func _physics_process(delta: float) -> void:
	for i in len(plant_meshes):
		var pmesh: MeshInstance3D = plant_meshes[i]
		pmesh.quaternion = Quaternion(Vector3.UP, (2 * int(i % 2 == 1) - 1) * 0.1 * delta * TAU) * pmesh.quaternion
