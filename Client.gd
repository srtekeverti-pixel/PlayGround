extends Node3D

var face := "👨‍💼"
var coat_color := Color("4973a2")

func _ready() -> void:
	_build_character()

func set_customer(icon: String, color: Color) -> void:
	face = icon
	coat_color = color
	for child in get_children():
		child.queue_free()
	_build_character()

func _build_character() -> void:
	var torso := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.37
	body_mesh.height = 1.25
	torso.mesh = body_mesh
	torso.position = Vector3(0, 1.0, 0)
	torso.material_override = _mat(coat_color)
	add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.34
	head_mesh.height = 0.68
	head.mesh = head_mesh
	head.position = Vector3(0, 1.82, 0)
	head.material_override = _mat(Color("f5c89a"))
	add_child(head)
	var hat := MeshInstance3D.new()
	var hat_mesh := SphereMesh.new()
	hat_mesh.radius = 0.35
	hat_mesh.height = 0.23
	hat.mesh = hat_mesh
	hat.position = Vector3(0, 2.09, 0)
	hat.material_override = _mat(Color("503b33"))
	add_child(hat)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
