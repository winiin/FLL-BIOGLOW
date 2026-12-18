extends CharacterBody3D

var drive_input := Vector2.ZERO
var turbo_enabled := false
var god_mode := true
var speed := 4.2
var turn_speed := 2.2
var beam_material: StandardMaterial3D

func _ready() -> void:
    _make_box(Vector3(0,0.48,0), Vector3(1.65,0.48,1.3), Color("#e6e9dd"))
    _make_box(Vector3(0,0.78,0), Vector3(0.95,0.16,0.8), Color("#d64d3f"))
    for side in [-1.0,1.0]:
        for z in [-0.43,0.43]:
            var wheel := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = 0.29
            mesh.bottom_radius = 0.29
            mesh.height = 0.2
            wheel.mesh = mesh
            wheel.rotation.z = PI/2
            wheel.position = Vector3(side*0.88,0.3,z)
            var material := StandardMaterial3D.new()
            material.albedo_color = Color("#202729")
            material.roughness = 0.7
            wheel.material_override = material
            add_child(wheel)
    _make_box(Vector3(0,1.12,0.32), Vector3(0.18,0.7,0.18), Color("#9acb54"))
    _make_box(Vector3(0,1.48,0.53), Vector3(0.9,0.13,0.16), Color("#8b999c"))
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.8,1.0,1.5)
    collision.shape = shape
    collision.position.y = 0.55
    add_child(collision)

func _physics_process(delta: float) -> void:
    var multiplier := 3.0 if turbo_enabled else 1.0
    var direction := -global_transform.basis.z
    velocity.x = direction.x * drive_input.y * speed * multiplier
    velocity.z = direction.z * drive_input.y * speed * multiplier
    rotate_y(-drive_input.x * turn_speed * delta)
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    else:
        velocity.y = -0.2
    move_and_slide()

func add_technic_beam(index: int) -> void:
    var beam := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.18,0.16,1.2)
    beam.mesh = mesh
    beam.position = Vector3(0,1.0 + float(index%4)*0.18,0)
    beam.rotation.y = float(index)*0.62
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("#8c9999") if index%2 == 0 else Color("#c84e42")
    material.metallic = 0.25
    beam.material_override = material
    add_child(beam)

func _make_box(pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh := BoxMesh.new()
    mesh.size = size
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.48
    part.material_override = material
    add_child(part)
