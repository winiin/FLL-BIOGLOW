extends Node3D

var mission_index := 0
var selected := false
var completed := false
var ring: MeshInstance3D

func setup(index: int, mission_title: String, mission_description: String, object_name: String) -> void:
    mission_index = index
    name = "Mission_%02d_%s" % [index+1, mission_title.replace(" ","_")]
    _make_box(Vector3(0,0.22,0), Vector3(1.8,0.44,1.45), Color("#89999a"))
    _make_box(Vector3(0,0.52,0), Vector3(1.3,0.16,1.05), Color("#e4e4d8"))
    _build_object(index)
    ring = MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 0.72
    torus.outer_radius = 0.82
    ring.mesh = torus
    ring.position.y = 0.06
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#a6df54")
    mat.emission_enabled = true
    mat.emission = Color("#4b9e37")
    mat.emission_energy_multiplier = 1.2
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.albedo_color.a = 0.65
    ring.material_override = mat
    add_child(ring)

func _build_object(index: int) -> void:
    match index:
        0,4,10:
            _make_box(Vector3(0,0.85,0), Vector3(0.85,0.42,0.7), Color("#92bd50"))
            for i in range(3):
                _make_box(Vector3(-0.3+i*0.3,1.25,0), Vector3(0.07,0.6,0.07), Color("#386c3d"))
        1,8:
            var sample := MeshInstance3D.new()
            sample.mesh = SphereMesh.new()
            sample.position.y = 1.05
            sample.scale = Vector3(0.28,0.22,0.28)
            var m := StandardMaterial3D.new()
            m.albedo_color = Color("#795538")
            sample.material_override = m
            add_child(sample)
        2,7:
            _make_box(Vector3(0,0.95,0), Vector3(0.12,1.0,0.12), Color("#43844b"))
            for i in range(5):
                var petal := MeshInstance3D.new()
                petal.mesh = SphereMesh.new()
                var a := TAU*float(i)/5.0
                petal.position = Vector3(cos(a)*0.42,1.45,sin(a)*0.42)
                petal.scale = Vector3(0.22,0.12,0.22)
                var m := StandardMaterial3D.new()
                m.albedo_color = Color("#b6e36a")
                m.emission_enabled = true
                m.emission = Color("#6cae43")
                petal.material_override = m
                add_child(petal)
        3,5,6:
            _make_box(Vector3(0,0.9,0), Vector3(1.0,0.15,0.22), Color("#c94e42"))
            _make_box(Vector3(0,1.2,0), Vector3(0.12,0.65,0.12), Color("#89999a"))
        _:
            _make_box(Vector3(0,0.95,0), Vector3(0.5,0.9,0.5), Color("#4d7b45"))

func set_selected(value: bool) -> void:
    selected = value
    if is_instance_valid(ring):
        ring.scale = Vector3.ONE * (1.15 if selected else 1.0)
        ring.visible = not completed

func set_completed() -> void:
    completed = true
    if is_instance_valid(ring):
        ring.visible = false

func _make_box(pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh := BoxMesh.new()
    mesh.size = size
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.68
    part.material_override = material
    add_child(part)
