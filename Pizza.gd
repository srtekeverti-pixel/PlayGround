extends Node3D

const TOPPING_COLORS := {
	"Сыр": Color("ffd34f"),
	"Пепперони": Color("d94b36"),
	"Грибы": Color("eee0c6")
}
var topping_count := 0
var base_material: StandardMaterial3D

func _ready() -> void:
	_build_pizza()

func _build_pizza() -> void:
	var crust := _make_body("Корочка", Vector3(0, 0.99, 0), Vector3(1.72, 0.18, 1.72), Color("d69546"), true)
	crust.rotation.y = 0.0
	var base := _make_body("Основа с соусом", Vector3(0, 1.09, 0), Vector3(1.54, 0.04, 1.54), Color("dd5135"), true)
	base_material = base.get_surface_override_material(0)

func add_topping(kind: String, position: Vector3) -> void:
	var color: Color = TOPPING_COLORS.get(kind, Color("ffd34f"))
	var food := RigidBody3D.new()
	food.name = kind
	food.mass = 0.08
	food.position = position
	food.linear_damp = 1.8
	food.angular_damp = 2.0
	food.contact_monitor = true
	food.max_contacts_reported = 2
	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.105 if kind == "Пепперони" else 0.09
	sphere.height = sphere.radius * 0.45
	mesh_instance.mesh = sphere
	mesh_instance.material_override = _material(color)
	mesh_instance.scale = Vector3(1.0, 0.5, 1.0)
	food.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.08
	collision.shape = shape
	food.add_child(collision)
	add_child(food)
	topping_count += 1

func add_sauce_swirl() -> void:
	if base_material:
		base_material.albedo_color = Color("e74e32")

func reset() -> void:
	for child in get_children():
		if child is RigidBody3D:
			child.queue_free()
	topping_count = 0

func _make_body(label: String, at: Vector3, size: Vector3, color: Color, is_static: bool) -> MeshInstance3D:
	var body: StaticBody3D = StaticBody3D.new() if is_static else StaticBody3D.new()
	body.name = label
	body.position = at
	add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = size.x * 0.5
	cylinder.bottom_radius = size.z * 0.5
	cylinder.height = size.y
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = _material(color)
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = size.x * 0.5
	shape.height = size.y
	collision.shape = shape
	body.add_child(collision)
	return mesh_instance

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material
