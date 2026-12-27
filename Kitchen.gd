extends Node3D

const PIZZA_SCENE := preload("res://Pizza.tscn")
const CLIENT_SCENE := preload("res://Client.tscn")
var camera: Camera3D
var pizza: Node3D
var customer: Node3D

func _ready() -> void:
	_build_room()
	pizza = PIZZA_SCENE.instantiate()
	pizza.position = Vector3(0, 0, 0.75)
	add_child(pizza)
	customer = CLIENT_SCENE.instantiate()
	customer.position = Vector3(0, 0, -2.1)
	add_child(customer)

func set_customer(icon: String, color: Color) -> void:
	customer.set_customer(icon, color)

func pizza_point(viewport_position: Vector2, viewport_size: Vector2) -> Variant:
	if not camera:
		return null
	var origin := camera.project_ray_origin(viewport_position)
	var direction := camera.project_ray_normal(viewport_position)
	var point := Plane(Vector3.UP, 1.13).intersects_ray(origin, direction)
	if point == null:
		return null
	var local := pizza.to_local(point)
	if Vector2(local.x, local.z).length() > 0.78:
		return null
	return local

func drop_topping(kind: String, local_point: Vector3) -> void:
	pizza.add_topping(kind, Vector3(local_point.x, 1.0, local_point.z))

func reset_pizza() -> void:
	pizza.reset()

func _build_room() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("f5dfbf")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff1d9")
	env.ambient_light_energy = 0.8
	environment.environment = env
	add_child(environment)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-52, -24, 0)
	key.light_color = Color("fff0d4")
	key.light_energy = 1.15
	key.shadow_enabled = false
	add_child(key)
	camera = Camera3D.new()
	camera.position = Vector3(0, 4.1, 7.25)
	camera.fov = 49
	camera.look_at(Vector3(0, 1.0, 0.15), Vector3.UP)
	add_child(camera)
	var wall := _box("Тёплая стена", Vector3(0, 1.9, -3.15), Vector3(8, 4, 0.25), Color("f5dfbf"))
	var counter := _box("Деревянная стойка", Vector3(0, 0.35, 0), Vector3(6.8, 0.7, 5.8), Color("b8794c"))
	_box("Столешница", Vector3(0, 0.77, 0), Vector3(6.9, 0.18, 5.9), Color("f2c587"))
	_box("Передняя панель", Vector3(0, -0.5, 2.5), Vector3(6.9, 2.3, 0.45), Color("c97f50"))
	# A friendly counter oven, assembled from low-poly boxes.
	_box("Духовка", Vector3(-2.05, 1.2, -1.25), Vector3(1.55, 1.25, 1.1), Color("e75b45"))
	_box("Окно духовки", Vector3(-2.05, 1.18, -0.68), Vector3(1.12, 0.58, 0.08), Color("563b35"))
	_box("Огонь в печи", Vector3(-2.05, 1.12, -0.62), Vector3(0.74, 0.18, 0.04), Color("ffbd58"))
	_box("Дымоход", Vector3(-2.05, 2.15, -1.45), Vector3(0.35, 0.75, 0.38), Color("c34b3c"))
	_box("Полка с ингредиентами", Vector3(2.0, 1.05, -1.3), Vector3(1.6, 0.22, 0.8), Color("ffe7bd"))
	_sphere("Томатный соус", Vector3(1.53, 1.35, -1.25), 0.25, Color("df4e37"))
	_sphere("Сыр", Vector3(2.08, 1.35, -1.25), 0.25, Color("ffd454"))
	_sphere("Грибы", Vector3(2.62, 1.35, -1.25), 0.25, Color("c4a07b"))
	_box("Окно", Vector3(0.0, 2.2, -3.0), Vector3(2.2, 1.6, 0.06), Color("96d2ca"))

func _box(label: String, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _mat(color)
	add_child(instance)
	return instance

func _sphere(label: String, at: Vector3, radius: float, color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _mat(color)
	add_child(instance)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.87
	return material
