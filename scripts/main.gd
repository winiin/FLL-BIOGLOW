extends Node3D

const RobotScript = preload("res://scripts/robot.gd")
const MissionScript = preload("res://scripts/mission.gd")

var robot: CharacterBody3D
var camera: Camera3D
var missions: Array[Node3D] = []
var selected_mission := 0
var completed: Dictionary = {}
var score := 0
var hud: CanvasLayer
var mission_label: Label
var score_label: Label
var status_label: Label
var timer_label: Label
var progress_label: Label
var turbo := false
var timer_running := false
var time_left := 150.0
var orbit_angle := 0.65
var orbit_pitch := 0.48
var orbit_distance := 38.0
var camera_target := Vector3.ZERO
var dragging := false
var last_mouse := Vector2.ZERO
var beam_count := 0
var best_score := 0
var game_mode := "training"
var route: Array[int] = []
var route_running := false
var team_mode := false
var current_turn := 1
var mode_buttons: Dictionary = {}
var team_fields: HBoxContainer
var player_one_input: LineEdit
var player_two_input: LineEdit
var turn_label: Label
var route_label: Label
var mode_label: Label
var mission_buttons: Array[Button] = []
var drive_buttons: Dictionary = {"forward": false, "back": false, "left": false, "right": false}
var drive_button_nodes: Dictionary = {}
var hud_panel: PanelContainer
var drive_overlay_panel: PanelContainer

const FIELD_WIDTH := 30.0
const FIELD_DEPTH := 22.0

const MISSION_DATA := [
	["Rail transfer", "Подъедь к направляющей, захвати подвижный груз манипулятором и перенеси его в зелёную зону у конца модели.", 15, Vector3(-1.5, 0.0, 9.2), "rail cargo"],
	["Growth loop", "Захвати образец у основания зелёной стойки и аккуратно доставь его в отмеченную зону рядом с моделью.", 15, Vector3(-6.5, 0.0, 0.5), "growth sample"],
	["Nursery gate", "Передним бампером сдвинь направляющую створку за красные стойки. Этот элемент нельзя поднять захватом.", 20, Vector3(-13.4, 0.0, 1.0), "nursery gate bar"],
	["Leaf spread", "Захвати биоматериал возле листовых лопастей и доставь его на площадку сбора.", 15, Vector3(-12.4, 0.0, -8.5), "leaf sample"],
	["Pollinator markers", "Перенеси цветной маркер от опоры к зелёной площадке. Для зачёта объект должен физически попасть в зону.", 20, Vector3(-9.0, 0.0, -9.4), "pollinator marker"],
	["Tree habitat", "Подбери груз у основания дерева и доставь его на площадку рядом с платформой обитания.", 20, Vector3(7.5, 0.0, -9.2), "habitat pod"],
	["Vine route", "Захвати биообразец у основания лианы и перенеси его в зону восстановления.", 15, Vector3(10.6, 0.0, -9.2), "vine sample"],
	["Branch restoration", "Подними объект у основания ветви и доставь его в зелёную зону рядом с моделью.", 15, Vector3(-7.0, 0.0, -9.4), "branch marker"],
	["Yellow wheel", "Толчками проверни жёлтое колесо до зелёной зоны. Здесь нужно толкать модель, а не поднимать её.", 20, Vector3(-4.6, 0.0, -9.4), "wheel rotor"],
	["Branch lever", "Подведи робота к рычагу и нажми на него передним бампером, чтобы переместить рычажный элемент в зелёную область.", 15, Vector3(1.5, 0.0, -4.5), "branch lever"],
	["Sapling nursery", "Перенеси саженец из рамки питомника в зелёный сектор сбора.", 20, Vector3(6.5, 0.0, 1.5), "young sapling"],
	["Growing bed", "Сдвинь красную крышку грядки передним бампером до зелёной зоны. Механизм должен переместиться физически.", 20, Vector3(13.0, 0.0, -3.5), "red bed cover"]
]

func _ready() -> void:
	_load_best_score()
	_build_world()
	_build_missions()
	_build_robot()
	_build_camera()
	_build_hud()
	_build_drive_overlay()
	# Start with the entire competition field visible; robot-follow is an optional camera mode.
	_camera_overview()
	_select_mission(0)
	set_process(true)

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a4c4ad")
	env.ambient_light_energy = 0.78
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -34, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	_box("Forest floor", Vector3(0, -0.48, 0), Vector3(36, 0.8, 28), Color("#294b36"))
	_box("BIOGLOW challenge mat", Vector3(0, -0.02, 0), Vector3(FIELD_WIDTH, 0.16, FIELD_DEPTH), Color("#a7bd83"))
	_add_static_box(Vector3(0, -0.07, 0), Vector3(36, 0.26, 28))
	_add_field_walls()

	# A winding river and two narrow crossings, echoing the supplied field map.
	_box("River west", Vector3(-7.2, 0.09, 0.0), Vector3(1.15, 0.08, 15.0), Color("#43aeb5"), 0.18)
	_box("River bend", Vector3(-3.8, 0.09, -2.0), Vector3(7.0, 0.08, 1.0), Color("#43aeb5"), 0.18)
	_box("River east", Vector3(1.0, 0.09, 1.8), Vector3(1.1, 0.08, 10.0), Color("#43aeb5"), 0.18)
	_box("River north", Vector3(4.0, 0.09, -4.0), Vector3(6.8, 0.08, 0.95), Color("#43aeb5"), 0.18)
	for i in range(7):
		_box("Bridge plank", Vector3(-7.2, 0.25, -5.0 + i * 1.65), Vector3(2.5, 0.18, 0.55), Color("#c9b48a"))
	for i in range(5):
		_box("Bridge plank east", Vector3(1.0, 0.25, -1.0 + i * 1.3), Vector3(2.5, 0.18, 0.48), Color("#c9b48a"))

	# Research/settlement area on the right side of the field.
	_box("Research district", Vector3(10.3, 0.12, 2.5), Vector3(7.0, 0.12, 8.0), Color("#87948a"))
	for i in range(4):
		_box("Lab building", Vector3(8.0 + (i % 2) * 3.4, 0.55, 0.3 + floor(float(i) / 2.0) * 3.3), Vector3(2.3, 0.8, 2.0), Color("#d9dfd1"))
	_box("Research table", Vector3(11.5, 0.55, 6.5), Vector3(2.5, 0.25, 1.2), Color("#6e8f79"))

	# Forest edge and scattered trees; keep the 12 mission stations clear.
	seed(310323)
	var protected := [
		Vector2(-1.5, 9.2), Vector2(-6.5, 0.5), Vector2(-13.4, 1.0),
		Vector2(-12.4, -8.5), Vector2(-9.0, -9.4), Vector2(7.5, -9.2),
		Vector2(10.6, -9.2), Vector2(-7.0, -9.4), Vector2(-4.6, -9.4),
		Vector2(1.5, -4.5), Vector2(6.5, 1.5), Vector2(13.0, -3.5)
	]
	for i in range(34):
		var p := Vector2(randf_range(-17.0, 17.0), randf_range(-13.0, 13.0))
		if absf(p.x) < 14.8 and absf(p.y) < 10.8:
			continue
		var clear := true
		for station in protected:
			if p.distance_to(station) < 2.8:
				clear = false
				break
		if clear:
			_tree(Vector3(p.x, 0, p.y))

	for glow_pos in [Vector3(-14.0, 0, -7.0), Vector3(-14.0, 0, 5.8), Vector3(14.0, 0, 7.0), Vector3(14.0, 0, -8.0), Vector3(-5.5, 0, 10.0), Vector3(4.5, 0, 10.0), Vector3(5.0, 0, -10.0), Vector3(-2.0, 0, -10.0)]:
		_glow_plant(glow_pos)

	_box("Robot base", Vector3(-13.0, 0.22, 9.2), Vector3(3.2, 0.4, 2.6), Color("#d64d3f"))
	_box("Base center", Vector3(-13.0, 0.45, 9.2), Vector3(2.5, 0.08, 1.9), Color("#e5e6d7"))

func _build_missions() -> void:
	for i in range(MISSION_DATA.size()):
		var data: Array = MISSION_DATA[i]
		var station := MissionScript.new()
		station.setup(i, data[0], data[1], data[2], data[4])
		station.position = data[3]
		station.mission_completed.connect(_on_mission_completed)
		add_child(station)
		missions.append(station)

func _glow_plant(pos: Vector3) -> void:
	var stem := _cylinder("Bioluminescent stem", pos + Vector3(0, 0.28, 0), 0.045, 0.56, Color("#6caa65"))
	var stem_mat := StandardMaterial3D.new()
	stem_mat.albedo_color = Color("#76c86c")
	stem_mat.emission_enabled = true
	stem_mat.emission = Color("#2c8f53")
	stem_mat.emission_energy_multiplier = 0.7
	stem.material_override = stem_mat
	for i in range(3):
		var angle := TAU * float(i) / 3.0
		var bulb := _sphere("BIOGLOW bulb", pos + Vector3(cos(angle) * 0.22, 0.55 + (i % 2) * 0.08, sin(angle) * 0.22), Vector3(0.16, 0.11, 0.16), Color("#b7f77a"))
		var bulb_mat := StandardMaterial3D.new()
		bulb_mat.albedo_color = Color("#b7f77a")
		bulb_mat.emission_enabled = true
		bulb_mat.emission = Color("#72ed62")
		bulb_mat.emission_energy_multiplier = 1.8
		bulb.material_override = bulb_mat

func _tree(pos: Vector3) -> void:
	_cylinder("Tree trunk", pos + Vector3(0, 0.95, 0), 0.22, 1.9, Color("#76543a"))
	for i in range(3):
		var crown := _sphere("Canopy", pos + Vector3(0, 1.95 + i * 0.38, 0), Vector3(1.1 - i * 0.12, 0.8, 1.05 - i * 0.1), Color("#2d6941") if i % 2 == 0 else Color("#477e49"))
		crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _build_robot() -> void:
	robot = RobotScript.new()
	# Spawn just outside the red launch platform so the robot is not buried
	# inside the platform mesh at the start of the round.
	robot.position = Vector3(-9.8, 0.12, 9.2)
	robot.name = "BIOGLOW_Robot"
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
	hud_panel = panel
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#091a14eF")
	panel_style.border_color = Color("#78965f")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(16)
	panel_style.shadow_color = Color(0, 0, 0, 0.38)
	panel_style.shadow_size = 14
	panel_style.content_margin_left = 12
	panel_style.content_margin_right = 12
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", panel_style)
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -354
	panel.offset_right = -14
	panel.offset_top = 14
	panel.custom_minimum_size = Vector2(340, 0)
	hud.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 680)
	panel.add_child(scroll)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	scroll.add_child(layout)

	var title := Label.new()
	title.text = "BIOGLOW  /  ROBOT MISSION CONTROL"
	title.add_theme_font_size_override("font_size", 18)
	layout.add_child(title)

	score_label = Label.new()
	score_label.add_theme_font_size_override("font_size", 17)
	layout.add_child(score_label)
	progress_label = Label.new()
	layout.add_child(progress_label)
	timer_label = Label.new()
	layout.add_child(timer_label)
	mode_label = Label.new()
	layout.add_child(mode_label)

	var separator := HSeparator.new()
	layout.add_child(separator)
	var modes_title := Label.new()
	modes_title.text = "GAME MODES"
	layout.add_child(modes_title)
	var modes_row := GridContainer.new()
	modes_row.columns = 2
	layout.add_child(modes_row)
	_add_mode_button(modes_row, "TRAINING", "training")
	_add_mode_button(modes_row, "TIME ATTACK", "time")
	_add_mode_button(modes_row, "STRATEGY", "strategy")
	_add_mode_button(modes_row, "ADVENTURE", "adventure")

	var mission_title_label := Label.new()
	mission_title_label.text = "MISSIONS  /  01–12"
	layout.add_child(mission_title_label)
	var mission_grid := GridContainer.new()
	mission_grid.columns = 4
	layout.add_child(mission_grid)
	for i in range(MISSION_DATA.size()):
		var mission_button := Button.new()
		mission_button.text = "%02d" % (i + 1)
		mission_button.focus_mode = Control.FOCUS_NONE
		mission_button.toggle_mode = true
		mission_button.pressed.connect(_select_mission.bind(i))
		mission_grid.add_child(mission_button)
		mission_buttons.append(mission_button)

	mission_label = Label.new()
	mission_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mission_label.custom_minimum_size = Vector2(340, 100)
	layout.add_child(mission_label)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size = Vector2(340, 42)
	layout.add_child(status_label)

	var nav := HBoxContainer.new()
	layout.add_child(nav)
	_add_button(nav, "← Миссия", func(): _select_mission(selected_mission - 1))
	_add_button(nav, "Следующая →", func(): _select_mission(selected_mission + 1))

	var route_title := Label.new()
	route_title.text = "STRATEGY ROUTE"
	layout.add_child(route_title)
	route_label = Label.new()
	route_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(route_label)
	var route_controls := GridContainer.new()
	route_controls.columns = 2
	layout.add_child(route_controls)
	_add_button(route_controls, "＋ В маршрут", _add_to_route)
	_add_button(route_controls, "▶ Старт маршрута", _start_route)
	_add_button(route_controls, "Очистить маршрут", _clear_route)

	var team_title := Label.new()
	team_title.text = "PLAYER MODE"
	layout.add_child(team_title)
	var team_row := HBoxContainer.new()
	layout.add_child(team_row)
	_add_button(team_row, "SOLO", func(): _set_team_mode(false))
	_add_button(team_row, "TEAM", func(): _set_team_mode(true))
	_add_button(team_row, "Следующий ход", _next_turn)
	team_fields = HBoxContainer.new()
	layout.add_child(team_fields)
	player_one_input = LineEdit.new()
	player_one_input.text = "Игрок 1"
	player_one_input.placeholder_text = "Игрок 1"
	team_fields.add_child(player_one_input)
	player_two_input = LineEdit.new()
	player_two_input.text = "Игрок 2"
	player_two_input.placeholder_text = "Игрок 2"
	team_fields.add_child(player_two_input)
	turn_label = Label.new()
	layout.add_child(turn_label)

	var controls_title := Label.new()
	controls_title.text = "ROBOT CONTROLS"
	layout.add_child(controls_title)
	var controls := GridContainer.new()
	controls.columns = 2
	layout.add_child(controls)
	_add_button(controls, "Захват / отпустить [F]", _grab_release)
	_add_button(controls, "Выдвинуть захват [R]", func(): _adjust_reach(0.22))
	_add_button(controls, "Убрать захват [T]", func(): _adjust_reach(-0.22))
	_add_button(controls, "Поднять манипулятор [C]", func(): _adjust_lift(0.12))
	_add_button(controls, "Опустить манипулятор [V]", func(): _adjust_lift(-0.12))
	_add_button(controls, "Турбо-моторы", _toggle_turbo)

	var drive_title := Label.new()
	drive_title.text = "РУЧНОЕ УПРАВЛЕНИЕ"
	layout.add_child(drive_title)
	var drive_pad := GridContainer.new()
	drive_pad.columns = 3
	drive_pad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(drive_pad)
	_add_drive_button(drive_pad, " ", "")
	_add_drive_button(drive_pad, "▲ ВПЕРЁД", "forward")
	_add_drive_button(drive_pad, " ", "")
	_add_drive_button(drive_pad, "◀", "left")
	_add_drive_button(drive_pad, "■ СТОП", "stop")
	_add_drive_button(drive_pad, "▶", "right")
	_add_drive_button(drive_pad, " ", "")
	_add_drive_button(drive_pad, "▼ НАЗАД", "back")
	_add_drive_button(drive_pad, " ", "")

	var timer_row := HBoxContainer.new()
	layout.add_child(timer_row)
	_add_button(timer_row, "Старт / пауза таймера", _toggle_timer)
	_add_button(timer_row, "Сброс раунда", _reset_round)
	_add_button(layout, "Добавить Technic-балку", _add_robot_part)

	var help := Label.new()
	help.text = "W/S или кнопки — ехать  ·  A/D — поворот  ·  F — захват/сброс\nR/T — вылет манипулятора  ·  C/V — поднять/опустить\nМышь — камера  ·  Колесо — масштаб"
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(help)
	_set_mode("training")
	_set_team_mode(false)
	_refresh_route()

func _add_drive_button(parent: Control, caption: String, direction: String) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(54, 34)
	if direction == "stop":
		button.pressed.connect(func():
			for key in drive_buttons.keys():
				drive_buttons[key] = false
			for key in drive_button_nodes.keys():
				drive_button_nodes[key].button_pressed = false
			robot.drive_input = Vector2.ZERO
			robot.velocity.x = 0.0
			robot.velocity.z = 0.0
		)
	elif direction.is_empty():
		button.disabled = true
	else:
		button.toggle_mode = true
		button.tooltip_text = "Нажми один раз, чтобы включить; повторно — выключить."
		button.toggled.connect(func(enabled: bool):
			drive_buttons[direction] = enabled
		)
		drive_button_nodes[direction] = button
	parent.add_child(button)

func _build_drive_overlay() -> void:
	var overlay_panel := PanelContainer.new()
	drive_overlay_panel = overlay_panel
	overlay_panel.anchor_left = 0.0
	overlay_panel.anchor_top = 0.0
	overlay_panel.offset_left = 16
	overlay_panel.offset_top = 16
	overlay_panel.custom_minimum_size = Vector2(230, 244)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#091a14eF")
	style.border_color = Color("#78965f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	overlay_panel.add_theme_stylebox_override("panel", style)
	hud.add_child(overlay_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	overlay_panel.add_child(column)
	var heading := Label.new()
	heading.text = "ROBOT DRIVE · нажми направление"
	column.add_child(heading)
	var pad := GridContainer.new()
	pad.columns = 3
	pad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(pad)
	_add_drive_button(pad, " ", "")
	_add_drive_button(pad, "▲", "forward")
	_add_drive_button(pad, " ", "")
	_add_drive_button(pad, "◀", "left")
	_add_drive_button(pad, "■ STOP", "stop")
	_add_drive_button(pad, "▶", "right")
	_add_drive_button(pad, " ", "")
	_add_drive_button(pad, "▼", "back")
	_add_drive_button(pad, " ", "")
	var camera_row := HBoxContainer.new()
	column.add_child(camera_row)
	_add_button(camera_row, "ОБЗОР КАРТЫ", _camera_overview)
	_add_button(camera_row, "К РОБОТУ", _camera_robot)

func _add_mode_button(parent: Control, caption: String, mode_name: String) -> void:
	var button := Button.new()
	button.text = caption
	button.toggle_mode = true
	button.pressed.connect(_set_mode.bind(mode_name))
	parent.add_child(button)
	mode_buttons[mode_name] = button

func _add_button(parent: Control, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)

func _box(label: String, pos: Vector3, size: Vector3, color: Color, roughness := 0.78) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(instance)
	return instance

func _cylinder(label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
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
	material.roughness = 0.82
	instance.material_override = material
	add_child(instance)
	return instance

func _sphere(label: String, pos: Vector3, scale_value: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale_value
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	instance.material_override = material
	add_child(instance)
	return instance

func _add_static_box(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_field_walls() -> void:
	_add_static_box(Vector3(0, 0.45, -11.2), Vector3(31, 0.9, 0.3))
	_add_static_box(Vector3(0, 0.45, 11.2), Vector3(31, 0.9, 0.3))
	_add_static_box(Vector3(-15.2, 0.45, 0), Vector3(0.3, 0.9, 22))
	_add_static_box(Vector3(15.2, 0.45, 0), Vector3(0.3, 0.9, 22))

func _process(delta: float) -> void:
	if is_instance_valid(robot):
		var horizontal := float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or drive_buttons["right"]) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or drive_buttons["left"])
		var vertical := float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or drive_buttons["forward"]) - float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or drive_buttons["back"])
		robot.drive_input = Vector2(horizontal, vertical)
		robot.turbo_enabled = turbo
	_update_camera()
	if timer_running:
		time_left = maxf(0.0, time_left - delta)
		if time_left <= 0.0:
			timer_running = false
			status_label.text = "Время вышло. Раунд завершён — можно сбросить и попробовать снова."
		_update_timer_label()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var over_hud := (is_instance_valid(hud_panel) and hud_panel.get_global_rect().has_point(event.position)) or (is_instance_valid(drive_overlay_panel) and drive_overlay_panel.get_global_rect().has_point(event.position))
			dragging = event.pressed and not over_hud
			last_mouse = event.position
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			orbit_distance = maxf(20.0, orbit_distance - 1.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			orbit_distance = minf(48.0, orbit_distance + 1.5)
	elif event is InputEventMouseMotion and dragging:
		var change: Vector2 = event.position - last_mouse
		orbit_angle -= change.x * 0.009
		orbit_pitch = clampf(orbit_pitch - change.y * 0.008, 0.16, 1.12)
		last_mouse = event.position
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F:
				_grab_release()
			KEY_R:
				_adjust_reach(0.22)
			KEY_T:
				_adjust_reach(-0.22)
			KEY_C:
				_adjust_lift(0.12)
			KEY_V:
				_adjust_lift(-0.12)
			KEY_SPACE:
				for key in drive_buttons.keys():
					drive_buttons[key] = false
				for key in drive_button_nodes.keys():
					drive_button_nodes[key].button_pressed = false
				robot.drive_input = Vector2.ZERO
				robot.velocity.x = 0.0
				robot.velocity.z = 0.0

func _camera_overview() -> void:
	# The HUD occupies the right side, so bias the field slightly left in the viewport.
	camera_target = Vector3(-2.0, 0.0, 0.0)
	orbit_distance = 43.0
	orbit_angle = 0.58
	orbit_pitch = 0.88
	_update_camera()

func _camera_robot() -> void:
	if not is_instance_valid(robot):
		return
	camera_target = robot.global_position + Vector3(0, 0.7, 0)
	orbit_distance = 16.0
	orbit_pitch = 0.55
	_update_camera()

func _update_camera() -> void:
	if not is_instance_valid(camera):
		return
	var offset := Vector3(sin(orbit_angle) * orbit_distance, orbit_distance * sin(orbit_pitch), cos(orbit_angle) * orbit_distance)
	camera.global_position = camera_target + offset
	camera.look_at(camera_target, Vector3.UP)

func _select_mission(index: int) -> void:
	selected_mission = posmod(index, MISSION_DATA.size())
	var data: Array = MISSION_DATA[selected_mission]
	var done := completed.has(selected_mission)
	mission_label.text = "МИССИЯ %02d / %02d  ·  %s\n%s\nНаграда: %d тренировочных очков" % [selected_mission + 1, MISSION_DATA.size(), data[0], data[1], data[2]]
	status_label.text = "Выполнено. Очки уже начислены." if done else "Робот должен выполнить действие физически: подъехать, захватить и доставить объект либо толкнуть механизм в зелёную зону."
	for i in range(missions.size()):
		missions[i].set_selected(i == selected_mission)
	_refresh_score()
	_refresh_mission_buttons()

func _grab_release() -> void:
	var message: String = robot.grab_or_release()
	status_label.text = message

func _adjust_reach(amount: float) -> void:
	robot.adjust_reach(amount)
	status_label.text = "Длина манипулятора изменена."

func _adjust_lift(amount: float) -> void:
	robot.adjust_lift(amount)
	status_label.text = "Положение манипулятора изменено."

func _on_mission_completed(index: int, points: int) -> void:
	if completed.has(index):
		return
	if game_mode == "time" and time_left <= 0.0:
		missions[index].reset_mission()
		status_label.text = "Время вышло — эта попытка не засчитана."
		return
	completed[index] = true
	score += points
	if score > best_score:
		best_score = score
		_save_best_score()
	status_label.text = "Миссия выполнена роботом! +%d тренировочных очков." % points
	if index == selected_mission:
		mission_label.text += "\n✓ ЗАДАНИЕ ВЫПОЛНЕНО"
	if team_mode:
		_next_turn()
	if route_running and route.size() > 0 and route[0] == index:
		route.pop_front()
		_refresh_route()
		if route.size() > 0:
			_select_mission(route[0])
		else:
			route_running = false
			status_label.text = "Маршрут завершён! Все запланированные миссии выполнены."
	_refresh_score()
	_refresh_mission_buttons()

func _refresh_score() -> void:
	score_label.text = "СЧЁТ: %d PTS   ·   РЕКОРД: %d" % [score, best_score]
	progress_label.text = "ВЫПОЛНЕНО: %d / %d" % [completed.size(), MISSION_DATA.size()]

func _toggle_turbo() -> void:
	turbo = not turbo
	status_label.text = "Турбо-моторы: " + ("ВКЛ" if turbo else "ВЫКЛ")

func _toggle_timer() -> void:
	if time_left <= 0.0:
		time_left = 150.0
	timer_running = not timer_running
	_update_timer_label()

func _update_timer_label() -> void:
	var seconds := int(ceil(time_left))
	timer_label.text = "ТАЙМЕР: %02d:%02d %s" % [seconds / 60, seconds % 60, "RUN" if timer_running else "PAUSE"]

func _reset_round() -> void:
	robot.reset_cargo()
	for mission in missions:
		mission.reset_mission()
	completed.clear()
	score = 0
	route.clear()
	route_running = false
	current_turn = 1
	time_left = 150.0
	timer_running = false
	robot.global_position = Vector3(-9.8, 0.12, 9.2)
	robot.rotation = Vector3.ZERO
	robot.velocity = Vector3.ZERO
	_select_mission(0)
	_camera_robot()
	_refresh_route()
	_update_turn_label()
	status_label.text = "Раунд сброшен. Все 12 заданий снова доступны."

func _set_mode(mode_name: String) -> void:
	game_mode = mode_name
	timer_running = false
	time_left = 150.0
	for key in mode_buttons.keys():
		mode_buttons[key].button_pressed = (key == game_mode)
	var labels := {
		"training": "TRAINING · свободная практика без лимита",
		"time": "TIME ATTACK · 02:30 на выполнение миссий",
		"strategy": "STRATEGY · составь маршрут и выполняй его по порядку",
		"adventure": "ADVENTURE · исследуй все 12 моделей и собери максимум очков"
	}
	mode_label.text = labels.get(game_mode, "TRAINING")
	_update_timer_label()
	status_label.text = labels.get(game_mode, "Режим изменён.")

func _set_team_mode(enabled: bool) -> void:
	team_mode = enabled
	current_turn = 1
	if is_instance_valid(team_fields):
		team_fields.visible = team_mode
	_update_turn_label()
	status_label.text = "Командный режим: " + ("2 игрока, ход меняется после каждой миссии." if team_mode else "Соло-режим.")

func _next_turn() -> void:
	if not team_mode:
		status_label.text = "Включи TEAM, чтобы переключать игроков."
		return
	current_turn = 2 if current_turn == 1 else 1
	_update_turn_label()

func _update_turn_label() -> void:
	if not is_instance_valid(turn_label):
		return
	if not team_mode:
		turn_label.text = "SOLO · играет один участник"
		return
	var player_name := player_one_input.text.strip_edges() if current_turn == 1 else player_two_input.text.strip_edges()
	if player_name.is_empty():
		player_name = "Игрок " + str(current_turn)
	turn_label.text = "TEAM · сейчас ходит: " + player_name

func _add_to_route() -> void:
	if completed.has(selected_mission):
		status_label.text = "Эта миссия уже выполнена — выбери другую."
		return
	if route.has(selected_mission):
		status_label.text = "Эта миссия уже есть в маршруте."
		return
	route.append(selected_mission)
	_refresh_route()
	status_label.text = "Миссия добавлена в маршрут."

func _start_route() -> void:
	if route.is_empty():
		status_label.text = "Сначала добавь хотя бы одну миссию в маршрут."
		return
	route_running = true
	_select_mission(route[0])
	status_label.text = "Маршрут начат. Робот должен физически выполнить каждую точку по порядку."

func _clear_route() -> void:
	route.clear()
	route_running = false
	_refresh_route()
	status_label.text = "Маршрут очищен."

func _refresh_route() -> void:
	if not is_instance_valid(route_label):
		return
	if route.is_empty():
		route_label.text = "Пока пусто — выбери миссию и нажми «В маршрут»."
		return
	var names := PackedStringArray()
	for index in route:
		names.append("%02d %s" % [index + 1, MISSION_DATA[index][0]])
	route_label.text = ("▶ " if route_running else "") + " → ".join(names)

func _refresh_mission_buttons() -> void:
	for i in range(mission_buttons.size()):
		var button := mission_buttons[i]
		button.text = "%02d ✓" % (i + 1) if completed.has(i) else "%02d" % (i + 1)
		button.button_pressed = (i == selected_mission)

func _load_best_score() -> void:
	var config := ConfigFile.new()
	if config.load("user://bioglow_score.cfg") == OK:
		best_score = int(config.get_value("scores", "best", 0))

func _save_best_score() -> void:
	var config := ConfigFile.new()
	config.set_value("scores", "best", best_score)
	config.save("user://bioglow_score.cfg")

func _add_robot_part() -> void:
	beam_count += 1
	robot.add_technic_beam(beam_count)
	status_label.text = "К конструктору добавлена Technic-балка №%d." % beam_count
