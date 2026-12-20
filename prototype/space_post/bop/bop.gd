extends Node3D

const FaceBuilder := preload("face_builder.gd")
const ToyMaterials := preload("toy_materials.gd")


func _ready() -> void:
	var colour := Color("#ffd24a")
	var material := ToyMaterials.flat_toon(colour)
	var body := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 96
	sphere.rings = 48
	body.mesh = sphere
	body.material_override = material
	add_child(body)
	FaceBuilder.build_face(self, 1.0, "classic", true, false)
	var arm := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.11
	capsule.height = 0.5
	arm.mesh = capsule
	arm.material_override = material
	arm.position = Vector3(0.9, -0.34, 0.15)
	add_child(arm)
