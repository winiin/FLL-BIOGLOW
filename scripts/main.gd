extends Node3D

const RobotScript = preload("res://scripts/robot.gd")
const MissionScript = preload("res://scripts/mission.gd")

var robot: CharacterBody3D
var camera: Camera3D
var missions: Array[Node3D] = []
var selected_mission := 0
var completed := {}
var score := 0
var hud: CanvasLayer
var status_label: Label
var mission_label: Label
var score_label: Label
var build_mode := false
var part_count := 0
var god_mode := true
var turbo := false
var ghost := false
var teleport := false
var orbit_angle := 0.65
var orbit_pitch := 0.55
var orbit_distance := 22.0
var dragging := false
var last_mouse := Vector2.ZERO

const MISSION_DATA := [
    ["Forest nursery", "Deliver young tree seedlings to the marked restoration plot.", 25, Vector3(-9,0,5), "Seedling crate"],
    ["Soil recovery", "Collect a soil sample and bring it to the research station.", 30, Vector3(-5,0,-3), "Soil sample"],
    ["Pollination", "Activate the pollination mechanism without disturbing the flower bed.", 20, Vector3(-1,0,7), "Flower actuator"],
    ["Habitat protection", "Move the habitat barrier into its marked position.", 25, Vector3(5,0,6), "Habitat barrier"],
    ["Seed collection", "Move the seed pod into the collection tray.", 20, Vector3(10,0,3), "Seed pod"],
    ["Water route", "Reach the river research station using the safe crossing.", 30, Vector3(9,0,-6), "River crossing"],
    ["Biodiversity monitor", "Activate the field sensor and leave its monitoring area.", 15, Vector3(3,0,-8), "Field sensor"],
    ["Pollinator transfer", "Move the pollinator marker to the target flower.", 25, Vector3(-3,0,-9), "Pollinator rail"],
    ["Sample analysis", "Place the collected sample into the correct lab tray.", 20, Vector3(7,0,-10), "Lab tray"],
    ["Forest restoration", "Raise the young tree model into its stable position.", 30, Vector3(-11,0,-7), "Young tree"],
    ["Habitat cleanup", "Move the debris object into the collection zone.", 15, Vector3(1,0,1), "Debris"],
    ["Return to base", "Return the robot to base to complete the expedition.", 20, Vector3(-12,0,10), "Base"]
]

func _ready() -> void:
    _build_world()
    _build_robot()
    _build_camera()
    _build_hud()
    _select_mission(0)

func _build_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.76, 0.68)
    env.ambient_light_energy = 0.7
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -32, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

    _box("Ground", Vector3(0,-0.45,0), Vector3(38,0.8,30), Color("#526c3f"))
    _add_ground_collision()
    _box("Competition mat", Vector3(0,0.02,0), Vector3(29,0.16,21), Color("#b7c98c"))
    _box("River", Vector3(-2,0.13,0), Vector3(2.2,0.08,28), Color("#38aeb3"), 0.22, 0.12)
    for i in range(9):
        _box("Bridge plank", Vector3(-2.0,0.28,-11.5 + i*2.8), Vector3(3.1,0.25,0.62), Color("#d0b88b"))
    for i in range(28):
        var x := randf_range(-18,18)
        var z := randf_range(-14,14)
        if Vector2(x,z).length() < 12.0:
            continue
        _tree(Vector3(x,0,z))
    _box("Research lab", Vector3(7,0.65,-9), Vector3(5.2,1.3,3.5), Color("#dedfce"))
    _box("Lab worktop", Vector3(7,1.38,-9), Vector3(5.5,0.18,3.8), Color("#8aa58a"))
    for i in range(4):
        _box("Nursery bed", Vector3(-11+i*1.5,0.2,-5), Vector3(1.15,0.4,2.0), Color("#795b3d"))

    for i in range(MISSION_DATA.size()):
        var data: Array = MISSION_DATA[i]
        var station := MissionScript.new()
        station.setup(i, data[0], data[1], data[4])
        station.position = data[3]
        add_child(station)
        missions.append(station)

    _box("Base platform", Vector3(-12,0.2,10), Vector3(3.4,0.4,2.7), Color("#d84d3e"))

func _tree(pos: Vector3) -> void:
    var trunk := _make_mesh(CylinderMesh.new(), Color("#76543a"))
    trunk.position = pos + Vector3(0,0.9,0)
    trunk.scale = Vector3(0.28,0.9,0.28)
    add_child(trunk)
    for i in range(3):
        var crown := _make_mesh(SphereMesh.new(), Color("#28583b") if i % 2 == 0 else Color("#477b45"))
        crown.position = pos + Vector3(0,1.9 + i*0.45,0)
        crown.scale = Vector3(1.15 - i*0.12,0.9,1.1 - i*0.1)
        add_child(crown)

func _build_robot() -> void:
    robot = RobotScript.new()
    robot.position = Vector3(-12,0.2,10)
    add_child(robot)

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    add_child(camera)
    _update_camera()

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18,18)
    panel.custom_minimum_size = Vector2(330,0)
    hud.add_child(panel)
    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 9)
    panel.add_child(layout)
    var title := Label.new()
    title.text = "BIOGLOW  /  FIELD CONTROL"
    title.add_theme_font_size_override("font_size", 20)
    layout.add_child(title)
    mission_label = Label.new()
    mission_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(mission_label)
    score_label = Label.new()
    layout.add_child(score_label)
    status_label = Label.new()
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(status_label)
    _add_button(layout, "Previous mission", func(): _select_mission(selected_mission - 1))
    _add_button(layout, "Next mission", func(): _select_mission(selected_mission + 1))
    _add_button(layout, "Complete mission", _complete_mission)
    _add_button(layout, "Add Technic beam", _add_robot_part)
    _add_button(layout, "Toggle God-Engineer", _toggle_god)
    _add_button(layout, "Toggle turbo motors", _toggle_turbo)
    _add_button(layout, "Teleport to mission", _teleport_to_mission)
    var help := Label.new()
    help.text = "WASD: drive   Q/E: rotate   SPACE: brake\nMouse drag: orbit camera   Wheel: zoom"
    help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout.add_child(help)

func _add_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.pressed.connect(action)
    parent.add_child(button)

func _box(label: String, pos: Vector3, size: Vector3, color: Color, roughness := 0.8, metallic := 0.0) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var instance := MeshInstance3D.new()
    instance.name = label
    instance.mesh = mesh
    instance.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    add_child(instance)
    return instance

func _make_mesh(mesh: PrimitiveMesh, color: Color) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    add_child(instance)
    return instance

func _process(delta: float) -> void:
    if is_instance_valid(robot):
        var horizontal := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
        var vertical := float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
        robot.drive_input = Vector2(horizontal, vertical)
        robot.turbo_enabled = turbo
        robot.god_mode = god_mode
    _update_camera()

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            dragging = event.pressed
            last_mouse = event.position
        elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
            orbit_distance = max(8.0, orbit_distance - 1.2)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            orbit_distance = min(42.0, orbit_distance + 1.2)
    elif event is InputEventMouseMotion and dragging:
        var change: Vector2 = event.position - last_mouse
        orbit_angle -= change.x * 0.008
        orbit_pitch = clamp(orbit_pitch - change.y * 0.006, 0.18, 1.15)
        last_mouse = event.position
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_Q:
            robot.rotate_y(0.18)
        elif event.keycode == KEY_E:
            robot.rotate_y(-0.18)
        elif event.keycode == KEY_SPACE:
            robot.velocity = Vector3.ZERO

func _update_camera() -> void:
    if not is_instance_valid(camera):
        return
    var target := robot.global_position + Vector3(0,0.8,0)
    var offset := Vector3(sin(orbit_angle)*orbit_distance, orbit_distance*sin(orbit_pitch), cos(orbit_angle)*orbit_distance)
    camera.global_position = target + offset
    camera.look_at(target, Vector3.UP)

func _select_mission(index: int) -> void:
    selected_mission = posmod(index, MISSION_DATA.size())
    var data: Array = MISSION_DATA[selected_mission]
    mission_label.text = "%02d / %02d  %s\n%s\nTarget: %s  ·  %d training pts" % [selected_mission+1, MISSION_DATA.size(), data[0], data[1], data[4], data[2]]
    status_label.text = "MISSION COMPLETE" if completed.has(selected_mission) else "Robot ready · drive to the highlighted model"
    for i in range(missions.size()):
        missions[i].set_selected(i == selected_mission)
    _refresh_score()

func _complete_mission() -> void:
    if completed.has(selected_mission):
        status_label.text = "This mission is already recorded."
        return
    var target: Vector3 = missions[selected_mission].global_position
    if robot.global_position.distance_to(target) > 3.2:
        status_label.text = "Too far from the model. Drive closer before interacting."
        return
    completed[selected_mission] = true
    score += int(MISSION_DATA[selected_mission][2])
    missions[selected_mission].set_completed()
    status_label.text = "Mission recorded. Verify the physical model and scoring criteria in your real FLL rulebook."
    _refresh_score()

func _refresh_score() -> void:
    score_label.text = "TRAINING SCORE  %d    |    MISSIONS %d / %d" % [score, completed.size(), MISSION_DATA.size()]

func _add_robot_part() -> void:
    part_count += 1
    robot.add_technic_beam(part_count)
    status_label.text = "Builder: %d prototype parts attached." % part_count

func _toggle_god() -> void:
    god_mode = not god_mode
    status_label.text = "God-Engineer: " + ("ON · snap assist" if god_mode else "OFF")

func _toggle_turbo() -> void:
    turbo = not turbo
    status_label.text = "Turbo motors: " + ("ON" if turbo else "OFF")

func _teleport_to_mission() -> void:
    robot.global_position = missions[selected_mission].global_position + Vector3(0,0,2.2)
    robot.velocity = Vector3.ZERO
    status_label.text = "Sandbox teleport activated."

func _add_ground_collision() -> void:
    var body := StaticBody3D.new()
    body.position = Vector3(0,-0.15,0)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(38,0.2,30)
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
