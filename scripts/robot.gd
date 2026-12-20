extends CharacterBody3D

var drive_input := Vector2.ZERO
var turbo_enabled := false
var speed := 5.5
var turn_speed := 2.15
var arm_extension := 0.35
var arm_lift := 0.0
var carried_item: RigidBody3D
var arm_pivot: Node3D
var claw_socket: Marker3D
var left_jaw: MeshInstance3D
var right_jaw: MeshInstance3D
var beam_count := 0
var wheel_meshes: Array[MeshInstance3D] = []

func _ready() -> void:
	_build_chassis()
	_build_wheels()
	_build_arm()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.85, 0.92, 1.55)
	collision.shape = shape
	collision.position.y = 0.5
	add_child(collision)

func _build_chassis() -> void:
	_make_box("Technic chassis", Vector3(0, 0.48, 0), Vector3(1.65, 0.42, 1.35), Color("#dfe5df"))
	_make_box("Battery hub", Vector3(0, 0.78, 0.18), Vector3(0.78, 0.2, 0.72), Color("#d64d3f"))
	# High-visibility locator so the robot is easy to spot on the full field.
	_make_box("Robot beacon mast", Vector3(0, 1.02, 0.12), Vector3(0.12, 0.34, 0.12), Color("#f2d34f"))
	var beacon := MeshInstance3D.new()
	beacon.name = "Robot beacon"
	var beacon_mesh := SphereMesh.new()
	beacon_mesh.radius = 0.19
	beacon_mesh.height = 0.38
	beacon.mesh = beacon_mesh
	beacon.position = Vector3(0, 1.25, 0.12)
	var beacon_material := StandardMaterial3D.new()
	beacon_material.albedo_color = Color("#fff06a")
	beacon_material.emission_enabled = true
	beacon_material.emission = Color("#ffe34d")
	beacon_material.emission_energy_multiplier = 2.2
	beacon.material_override = beacon_material
	add_child(beacon)
	_make_box("Front bumper", Vector3(0, 0.36, -0.8), Vector3(1.55, 0.18, 0.16), Color("#8b999c"))
	_make_box("Rear bumper", Vector3(0, 0.36, 0.78), Vector3(1.55, 0.18, 0.16), Color("#8b999c"))
	# High-contrast locator ring makes the playable robot easy to find in overview.
	var locator := MeshInstance3D.new()
	locator.name = "Robot locator ring"
	var locator_mesh := TorusMesh.new()
	locator_mesh.inner_radius = 1.02
	locator_mesh.outer_radius = 1.13
	locator.mesh = locator_mesh
	locator.rotation.x = PI / 2.0
	locator.position.y = 0.12
	var locator_material := StandardMaterial3D.new()
	locator_material.albedo_color = Color("#f5df55")
	locator_material.emission_enabled = true
	locator_material.emission = Color("#f5c928")
	locator_material.emission_energy_multiplier = 1.4
	locator.material_override = locator_material
	add_child(locator)
	# Front lamps mark the robot nose when the full field is shown.
	for x in [-0.48, 0.48]:
		var lamp := _make_box("Front locator lamp", Vector3(x, 0.52, -0.91), Vector3(0.2, 0.12, 0.06), Color("#b7f77a"))
		var lamp_material := StandardMaterial3D.new()
		lamp_material.albedo_color = Color("#b7f77a")
		lamp_material.emission_enabled = true
		lamp_material.emission = Color("#72ed62")
		lamp_material.emission_energy_multiplier = 1.6
		lamp.material_override = lamp_material
	for x in [-0.48, 0.48]:
		for z in [-0.34, 0.34]:
			_make_box("Technic cross beam", Vector3(x, 0.72, z), Vector3(0.12, 0.12, 0.92), Color("#a6b2b0"))

func _build_wheels() -> void:
	# Four independently visible Technic wheels, not two oversized side rollers.
	for side in [-1.0, 1.0]:
		for axle_z in [-0.48, 0.48]:
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.34
			mesh.bottom_radius = 0.34
			mesh.height = 0.22
			wheel.mesh = mesh
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(side * 0.91, 0.31, axle_z)
			var material := StandardMaterial3D.new()
			material.albedo_color = Color("#202729")
			material.roughness = 0.76
			wheel.material_override = material
			add_child(wheel)
			wheel_meshes.append(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.13
			hub_mesh.bottom_radius = 0.13
			hub_mesh.height = 0.24
			hub.mesh = hub_mesh
			hub.rotation.z = PI / 2.0
			hub.position = Vector3(side * 0.92, 0.31, axle_z)
			var hub_mat := StandardMaterial3D.new()
			hub_mat.albedo_color = Color("#c5d0ce")
			hub.material_override = hub_mat
			add_child(hub)

func _build_arm() -> void:
	arm_pivot = Node3D.new()
	arm_pivot.name = "FrontManipulator"
	arm_pivot.position = Vector3(0, 0.82, -0.62)
	add_child(arm_pivot)
	_make_box("Arm support", Vector3(0, 0.1, -0.08), Vector3(0.16, 0.24, 0.32), Color("#8c9b9a"), arm_pivot)
	_make_box("Reach beam", Vector3(0, 0.0, -0.35), Vector3(0.18, 0.16, 0.62), Color("#d64d3f"), arm_pivot)
	_make_box("Cross axle", Vector3(0, -0.02, -0.68), Vector3(0.62, 0.13, 0.13), Color("#8b999c"), arm_pivot)
	claw_socket = Marker3D.new()
	claw_socket.name = "ClawSocket"
	claw_socket.position = Vector3(0, -0.02, -0.42 - arm_extension)
	arm_pivot.add_child(claw_socket)
	left_jaw = _make_box("Left claw", Vector3(-0.24, -0.04, -0.44 - arm_extension), Vector3(0.12, 0.16, 0.5), Color("#e6c34a"), arm_pivot)
	right_jaw = _make_box("Right claw", Vector3(0.24, -0.04, -0.44 - arm_extension), Vector3(0.12, 0.16, 0.5), Color("#e6c34a"), arm_pivot)
	_make_box("Claw crossbar", Vector3(0, -0.04, -0.64 - arm_extension), Vector3(0.56, 0.12, 0.12), Color("#8b999c"), arm_pivot)
	_update_arm_geometry()

func _physics_process(delta: float) -> void:
	var multiplier := 1.65 if turbo_enabled else 1.0
	var turn := clampf(drive_input.x, -1.0, 1.0)
	var throttle := clampf(drive_input.y, -1.0, 1.0)
	if absf(throttle) > 0.01:
		rotate_y(-turn * turn_speed * delta)
		var forward := -global_transform.basis.z
		var target_velocity := forward * throttle * speed * multiplier
		velocity.x = move_toward(velocity.x, target_velocity.x, 22.0 * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, 22.0 * delta)
	elif absf(turn) > 0.01:
		rotate_y(-turn * turn_speed * delta)
		velocity.x = move_toward(velocity.x, 0.0, 22.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 22.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.18
	move_and_slide()
	# CharacterBody3D does not automatically push rigid bodies. Transfer momentum
	# on bumper contact so push-only FLL missions can actually be completed.
	for collision_index in range(get_slide_collision_count()):
		var hit := get_slide_collision(collision_index)
		var body := hit.get_collider()
		if body is RigidBody3D and body.is_in_group("push_object"):
			var push_direction := Vector3(velocity.x, 0.0, velocity.z)
			if push_direction.length() > 0.05:
				body.apply_central_impulse(push_direction.normalized() * minf(push_direction.length() * 0.22, 1.8))
	for wheel in wheel_meshes:
		wheel.rotate_object_local(Vector3.UP, -drive_input.y * speed * multiplier * delta / 0.34)

func _update_arm_geometry() -> void:
	if not is_instance_valid(claw_socket):
		return
	claw_socket.position.z = -0.42 - arm_extension
	left_jaw.position = Vector3(-0.24, -0.04, -0.44 - arm_extension)
	right_jaw.position = Vector3(0.24, -0.04, -0.44 - arm_extension)
	for node in arm_pivot.get_children():
		if node is MeshInstance3D and node.name == "Reach beam":
			node.position.z = -0.35 - arm_extension * 0.5
			node.scale.z = (0.62 + arm_extension) / 0.62
		elif node is MeshInstance3D and node.name == "Cross axle":
			node.position.z = -0.68 - arm_extension
		elif node is MeshInstance3D and node.name == "Claw crossbar":
			node.position.z = -0.64 - arm_extension
	arm_pivot.rotation.x = arm_lift

func adjust_reach(amount: float) -> void:
	arm_extension = clamp(arm_extension + amount, 0.0, 1.15)
	_update_arm_geometry()

func adjust_lift(amount: float) -> void:
	arm_lift = clamp(arm_lift + amount, -0.55, 0.5)
	_update_arm_geometry()

func grab_or_release() -> String:
	if is_instance_valid(carried_item):
		var released := carried_item
		var world := get_tree().current_scene
		released.reparent(world, true)
		released.global_position = claw_socket.global_position + (-global_transform.basis.z * 0.28)
		released.collision_layer = 1
		released.collision_mask = 1
		released.freeze = false
		released.linear_velocity = Vector3.ZERO
		released.angular_velocity = Vector3.ZERO
		released.apply_central_impulse(-global_transform.basis.z * 0.22 + Vector3.UP * 0.05)
		carried_item = null
		_set_claw_open(true)
		return "Груз отпущен. Доставь его в зелёную зону."
	var nearest: RigidBody3D
	var nearest_distance := 2.25
	var forward := -global_transform.basis.z
	for candidate in get_tree().get_nodes_in_group("mission_item"):
		if not candidate is RigidBody3D:
			continue
		var distance: float = claw_socket.global_position.distance_to(candidate.global_position)
		var direction := (candidate.global_position - global_position).normalized()
		if distance < nearest_distance and forward.dot(direction) > 0.35:
			nearest = candidate
			nearest_distance = distance
	if not is_instance_valid(nearest):
		for push_target in get_tree().get_nodes_in_group("push_object"):
			if claw_socket.global_position.distance_to(push_target.global_position) < 3.5:
				return "Эта модель рассчитана на толкание: подведи передний бампер и сдвинь элемент в зелёную зону."
		return "Подъедь ближе и направь захват на объект."
	carried_item = nearest
	carried_item.freeze = true
	carried_item.linear_velocity = Vector3.ZERO
	carried_item.angular_velocity = Vector3.ZERO
	carried_item.collision_layer = 0
	carried_item.collision_mask = 0
	carried_item.reparent(claw_socket, false)
	carried_item.transform = Transform3D.IDENTITY
	carried_item.position = Vector3(0, 0, -0.18)
	carried_item.rotation = Vector3.ZERO
	_set_claw_open(false)
	return "Захват сработал: " + carried_item.name

func _set_claw_open(opened: bool) -> void:
	if not is_instance_valid(left_jaw) or not is_instance_valid(right_jaw):
		return
	var gap := 0.24 if opened else 0.13
	left_jaw.position.x = -gap
	right_jaw.position.x = gap

func reset_cargo() -> void:
	if is_instance_valid(carried_item):
		var item := carried_item
		item.reparent(get_tree().current_scene, true)
		item.collision_layer = 1
		item.collision_mask = 1
		item.freeze = false
		carried_item = null
		_set_claw_open(true)

func add_technic_beam(index: int) -> void:
	beam_count += 1
	var beam := _make_box("Builder beam " + str(index), Vector3(0, 1.05 + float(index % 4) * 0.15, 0.1), Vector3(0.14, 0.14, 1.0), Color("#8c9999"))
	beam.rotation.y = float(index) * 0.62

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color, parent: Node = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.52
	part.material_override = material
	if parent == null:
		add_child(part)
	else:
		parent.add_child(part)
	return part
