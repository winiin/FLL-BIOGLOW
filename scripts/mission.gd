extends Node3D

signal mission_completed(mission_index: int, points: int)

var mission_index := 0
var mission_title := ""
var mission_description := ""
var training_points := 10
var selected := false
var completed := false
var item: RigidBody3D
var goal_area: Area3D
var goal_ring: MeshInstance3D
var item_title := ""

func setup(index: int, title: String, description: String, points: int, cargo_name: String) -> void:
	mission_index = index
	mission_title = title
	mission_description = description
	training_points = points
	item_title = cargo_name
	name = "Mission_%02d" % (index + 1)
	_build_platform()
	_build_model()
	_build_item()
	_build_goal()

func _build_platform() -> void:
	var body := StaticBody3D.new()
	body.name = "ModelBase"
	add_child(body)
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(2.0, 0.35, 1.8)
	shape.shape = box_shape
	shape.position.y = 0.255
	body.add_child(shape)
	_make_box("Model plinth", Vector3(0, 0.18, 0), Vector3(2.0, 0.35, 1.8), Color("#7b8d7c"), body)
	_make_box("Model top", Vector3(0, 0.39, 0), Vector3(1.82, 0.08, 1.62), Color("#c8d1b4"), body)

func _build_model() -> void:
	var green := Color("#4b9651")
	var light_green := Color("#9acb56")
	var brown := Color("#76543a")
	var red := Color("#d64d3f")
	var grey := Color("#8b999c")
	match mission_index:
		0:
			# Long two-rail mechanism with a movable end carriage.
			_make_box("Rail A", Vector3(0, 1.05, -0.45), Vector3(2.35, 0.10, 0.12), Color("#202729"))
			_make_box("Rail B", Vector3(0, 1.05, 0.45), Vector3(2.35, 0.10, 0.12), Color("#202729"))
			_make_box("Red end stop", Vector3(-1.05, 0.9, 0), Vector3(0.3, 0.38, 0.7), red)
			_make_box("Slider carriage", Vector3(0.8, 1.0, 0), Vector3(0.45, 0.3, 0.65), grey)
		1:
			# Upright green stalk and loop structure.
			_make_box("Stem", Vector3(0, 1.1, 0), Vector3(0.18, 1.45, 0.18), green)
			_make_torus("Growth loop", Vector3(0, 1.75, 0), Color("#d7df4c"), 0.52, 0.62)
			_make_box("Root plate", Vector3(0, 0.72, 0), Vector3(1.2, 0.16, 0.9), light_green)
		2:
			# Raised planting bed with two red guide posts.
			_make_box("Plant bed", Vector3(0, 0.82, 0), Vector3(1.65, 0.42, 1.2), green)
			for x in [-0.62, 0.62]:
				_make_box("Guide post", Vector3(x, 1.35, -0.2), Vector3(0.16, 1.0, 0.16), red)
			_make_box("Top rail", Vector3(0, 1.78, -0.2), Vector3(1.4, 0.12, 0.16), grey)
		3:
			# Three broad leaf/petal arms.
			for i in range(3):
				var angle := TAU * float(i) / 3.0
				var leaf := _make_box("Leaf blade", Vector3(cos(angle) * 0.55, 0.95, sin(angle) * 0.55), Vector3(1.25, 0.12, 0.42), green)
				leaf.rotation.y = -angle
				leaf.rotation.z = -0.12
				_make_box("Leaf stalk", Vector3(cos(angle) * 0.24, 0.82, sin(angle) * 0.24), Vector3(0.75, 0.1, 0.12), light_green)
		4:
			# White support frame with colored vertical pollinator markers.
			_make_box("White support", Vector3(0.55, 1.15, 0), Vector3(0.22, 1.5, 0.22), Color("#e8ece7"))
			_make_box("Top crossbar", Vector3(0.55, 1.9, 0), Vector3(1.0, 0.16, 0.22), grey)
			for i in range(3):
				_make_cylinder("Flower marker", Vector3(-0.5 + i * 0.35, 1.2, -0.4), 0.13, 0.7, [Color("#e6bd42"), Color("#e66d55"), Color("#77b9a0")][i])
		5:
			# Large habitat tree with a platform and hanging vine.
			_make_cylinder("Tree trunk", Vector3(0, 1.05, 0), 0.22, 1.8, brown)
			_make_sphere("Tree canopy", Vector3(0, 2.15, 0), Vector3(1.0, 0.58, 0.9), green)
			_make_box("Habitat deck", Vector3(0.55, 0.75, 0), Vector3(1.0, 0.16, 1.0), grey)
			_make_box("Vine", Vector3(0.8, 1.25, 0.35), Vector3(0.12, 1.0, 0.12), light_green)
		6:
			# Curved branch and climbing vine.
			_make_cylinder("Tree stem", Vector3(-0.25, 1.05, 0), 0.18, 1.8, brown)
			_make_box("Branch", Vector3(0.45, 1.85, 0), Vector3(1.35, 0.14, 0.16), brown)
			_make_torus("Vine loop", Vector3(0.65, 1.45, 0), green, 0.38, 0.47)
			_make_sphere("Canopy", Vector3(-0.2, 2.05, 0), Vector3(0.75, 0.45, 0.7), light_green)
		7:
			# Tree trunk with a raised branch and a small flower top.
			_make_cylinder("Tree trunk", Vector3(0, 1.1, 0), 0.2, 1.9, brown)
			_make_box("Branch arm", Vector3(0.48, 1.85, 0), Vector3(1.15, 0.14, 0.14), green)
			_make_sphere("Flower crown", Vector3(0.6, 2.25, 0), Vector3(0.35, 0.25, 0.35), Color("#d6a4d9"))
			_make_box("Root ledge", Vector3(0, 0.7, 0), Vector3(1.2, 0.18, 1.0), brown)
		8:
			# Yellow wheel and upright gate.
			_make_cylinder("Wheel axle", Vector3(-0.25, 1.25, 0), 0.12, 1.0, grey)
			_make_torus("Yellow wheel", Vector3(-0.25, 1.45, 0), Color("#e5c43b"), 0.42, 0.52)
			_make_box("Gate post", Vector3(0.75, 1.25, 0), Vector3(0.18, 1.55, 0.18), grey)
			_make_box("Gate foot", Vector3(0.75, 0.65, 0), Vector3(0.75, 0.14, 0.75), green)
		9:
			# Angled branch/lever with a red handle.
			var lever := _make_box("Branch lever", Vector3(0, 1.2, 0), Vector3(1.7, 0.16, 0.2), brown)
			lever.rotation.z = -0.28
			_make_box("Red handle", Vector3(0.78, 1.55, 0), Vector3(0.25, 0.22, 0.28), red)
			_make_cylinder("Pivot", Vector3(-0.25, 0.82, 0), 0.2, 0.35, grey)
		10:
			# Rectangular nursery frame with three saplings.
			_make_box("Nursery left", Vector3(-1.0, 0.8, 0), Vector3(0.12, 0.9, 2.0), grey)
			_make_box("Nursery right", Vector3(1.0, 0.8, 0), Vector3(0.12, 0.9, 2.0), grey)
			_make_box("Nursery front", Vector3(0, 0.8, 0.92), Vector3(2.0, 0.9, 0.12), grey)
			_make_box("Nursery back", Vector3(0, 0.8, -0.92), Vector3(2.0, 0.9, 0.12), grey)
			for x in [-0.55, 0, 0.55]:
				_make_cylinder("Sapling stem", Vector3(x, 1.25, 0), 0.06, 0.8, brown)
				_make_sphere("Sapling crown", Vector3(x, 1.72, 0), Vector3(0.28, 0.2, 0.28), green)
		_:
			# Raised rectangular bed with a red moving cover.
			_make_box("Growing bed", Vector3(0, 0.82, 0), Vector3(1.8, 0.42, 1.4), green)
			_make_box("Red cover", Vector3(0, 1.15, -0.35), Vector3(1.35, 0.18, 0.48), red)
			_make_box("Side rail", Vector3(0.9, 1.1, 0), Vector3(0.12, 0.75, 1.25), grey)

func _build_item() -> void:
	item = RigidBody3D.new()
	item.name = "Movable_" + item_title.replace(" ", "_")
	item.mass = 0.35
	item.gravity_scale = 1.0
	item.linear_damp = 1.8
	item.angular_damp = 2.2
	if mission_index in [2, 8, 9, 11]:
		item.add_to_group("push_object")
	else:
		item.add_to_group("mission_item")
	var shape_node := CollisionShape3D.new()
	var mesh := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#c75b43") if mission_index == 11 else [Color("#d7bd4c"), Color("#8a6844"), Color("#75b94c"), Color("#c75b43")][mission_index % 4]
	material.roughness = 0.55
	mesh.material_override = material
	match mission_index:
		0, 9:
			var rail_shape := BoxShape3D.new()
			rail_shape.size = Vector3(0.78, 0.34, 0.42)
			shape_node.shape = rail_shape
			var rail_mesh := BoxMesh.new()
			rail_mesh.size = Vector3(0.74, 0.3, 0.38)
			mesh.mesh = rail_mesh
		1, 5, 7:
			var sample_shape := SphereShape3D.new()
			sample_shape.radius = 0.31
			shape_node.shape = sample_shape
			var sample_mesh := SphereMesh.new()
			mesh.mesh = sample_mesh
			mesh.scale = Vector3(0.62, 0.62, 0.62)
		2:
			var gate_shape := BoxShape3D.new()
			gate_shape.size = Vector3(0.82, 0.24, 0.34)
			shape_node.shape = gate_shape
			var gate_mesh := BoxMesh.new()
			gate_mesh.size = Vector3(0.78, 0.2, 0.3)
			mesh.mesh = gate_mesh
		10:
			var sapling_shape := BoxShape3D.new()
			sapling_shape.size = Vector3(0.62, 0.52, 0.62)
			shape_node.shape = sapling_shape
			var sapling_mesh := BoxMesh.new()
			sapling_mesh.size = Vector3(0.58, 0.48, 0.58)
			mesh.mesh = sapling_mesh
		11:
			var cover_shape := BoxShape3D.new()
			cover_shape.size = Vector3(0.95, 0.2, 0.48)
			shape_node.shape = cover_shape
			var cover_mesh := BoxMesh.new()
			cover_mesh.size = Vector3(0.92, 0.17, 0.45)
			mesh.mesh = cover_mesh
		3, 6:
			var leaf_shape := BoxShape3D.new()
			leaf_shape.size = Vector3(0.72, 0.28, 0.38)
			shape_node.shape = leaf_shape
			var leaf_mesh := SphereMesh.new()
			mesh.mesh = leaf_mesh
			mesh.scale = Vector3(0.85, 0.25, 0.45)
		4, 8:
			var marker_shape := CylinderShape3D.new()
			marker_shape.radius = 0.25
			marker_shape.height = 0.48
			shape_node.shape = marker_shape
			var marker_mesh := CylinderMesh.new()
			marker_mesh.top_radius = 0.24
			marker_mesh.bottom_radius = 0.24
			marker_mesh.height = 0.45
			mesh.mesh = marker_mesh
	shape_node.position.y = 0.0
	item.add_child(shape_node)
	item.add_child(mesh)
	if mission_index in [1, 3, 5, 6, 7, 10]:
		var sprout := MeshInstance3D.new()
		var sprout_mesh := SphereMesh.new()
		sprout.mesh = sprout_mesh
		sprout.position.y = 0.34
		sprout.scale = Vector3(0.32, 0.22, 0.32)
		var sprout_mat := StandardMaterial3D.new()
		sprout_mat.albedo_color = Color("#8bd35c")
		sprout_mat.emission_enabled = true
		sprout_mat.emission = Color("#4a9e43")
		sprout.material_override = sprout_mat
		item.add_child(sprout)
	item.position = Vector3(-0.1, 0.95, 0.72)
	add_child(item)

func _build_goal() -> void:
	goal_area = Area3D.new()
	goal_area.name = "DeliveryZone"
	var goal_offset := Vector3(1.85, 0.82, -0.55)
	if mission_index in [3, 4, 5, 6, 7, 8]:
		goal_offset = Vector3(0.0, 0.82, 1.85)
	elif mission_index == 11:
		goal_offset = Vector3(-1.85, 0.82, -0.55)
	goal_area.position = goal_offset
	goal_area.collision_layer = 0
	goal_area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, 0.7, 1.5)
	shape.shape = box
	goal_area.add_child(shape)
	goal_area.body_entered.connect(_on_goal_body_entered)
	add_child(goal_area)
	goal_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.58
	torus.outer_radius = 0.72
	goal_ring.mesh = torus
	goal_ring.position = Vector3(goal_offset.x, 0.12, goal_offset.z)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#a8e76a")
	material.emission_enabled = true
	material.emission = Color("#5ba94b")
	material.emission_energy_multiplier = 1.0
	goal_ring.material_override = material
	add_child(goal_ring)
	_make_box("Delivery arrow", Vector3(goal_offset.x * 0.55, 0.16, goal_offset.z * 0.55), Vector3(0.55, 0.08, 0.12), Color("#a8e76a"))

func _on_goal_body_entered(body: Node3D) -> void:
	if completed or body != item:
		return
	if item.freeze:
		return
	completed = true
	item.freeze = true
	item.linear_velocity = Vector3.ZERO
	item.angular_velocity = Vector3.ZERO
	goal_ring.visible = false
	emit_signal("mission_completed", mission_index, training_points)

func set_selected(value: bool) -> void:
	selected = value
	if is_instance_valid(goal_ring):
		goal_ring.scale = Vector3.ONE * (1.16 if selected else 1.0)
		goal_ring.visible = not completed

func reset_mission() -> void:
	completed = false
	if is_instance_valid(item):
		if item.get_parent() != self:
			item.reparent(self, true)
		item.freeze = false
		item.collision_layer = 1
		item.collision_mask = 1
		item.position = Vector3(-0.1, 0.95, 0.72)
		item.rotation = Vector3.ZERO
		item.linear_velocity = Vector3.ZERO
		item.angular_velocity = Vector3.ZERO
	if is_instance_valid(goal_ring):
		goal_ring.visible = true

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color, parent: Node = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	instance.material_override = material
	if parent == null:
		add_child(instance)
	else:
		parent.add_child(instance)
	return instance

func _make_cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.7
	instance.material_override = material
	add_child(instance)
	return instance

func _make_sphere(label: String, pos: Vector3, scale_value: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale_value
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	instance.material_override = material
	add_child(instance)
	return instance

func _make_torus(label: String, pos: Vector3, color: Color, inner: float, outer: float) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.58
	instance.material_override = material
	add_child(instance)
	return instance
