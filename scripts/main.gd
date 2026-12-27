extends Node3D

const START_ENERGY := 3
var energy := [START_ENERGY, START_ENERGY]
var current_player := 0
var mode := "ai"
var round_number := 1
var game_active := false
var busy := false
var ui: Control
var ui_layer: CanvasLayer
var status_label: Label
var energy_label: Label
var round_label: Label
var action_button: Button
var mode_button: Button
var log_label: Label
var character_player: Node3D
var hands_root: Node3D
var character_opponent: Node3D
var idle_time := 0.0
var shield := [false, false]
var screen_label: Label3D
var item_root: Node3D
var item_visual: Node3D
var camera_node: Camera3D
var menu_title: Label3D
var drag_camera := false

func _ready() -> void:
	_build_3d_table()
	_build_ui()
	_show_menu()

func _build_3d_table() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.045, 0.075)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.8)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_sky_contribution = 0.25
	environment.environment = env
	add_child(environment)
	camera_node = Camera3D.new()
	camera_node.position = Vector3(0, 2.35, 5.25)
	camera_node.fov = 58
	camera_node.current = true
	add_child(camera_node)
	camera_node.look_at(Vector3(0, 1.15, -2.2), Vector3.UP)

	var wood := _material(Color(0.12, 0.075, 0.055), 0.18, 0.3)
	var edge := _material(Color(0.30, 0.18, 0.11), 0.25, 0.28)
	_box(self, Vector3(0, -0.30, 0), Vector3(6.6, 0.34, 4.6), edge)
	_box(self, Vector3(0, -0.10, 0), Vector3(6.35, 0.12, 4.35), wood)
	for x in [-2.75, 2.75]:
		for z in [-1.8, 1.8]:
			_box(self, Vector3(x, -1.05, z), Vector3(0.28, 1.55, 0.28), edge)
	_box(self, Vector3(0, -0.025, 0), Vector3(5.8, 0.035, 3.8), _material(Color(0.035, 0.11, 0.12), 0.1, 0.5))
	_box(self, Vector3(0, 0.045, 0), Vector3(5.65, 0.025, 3.65), _material(Color(0.055, 0.065, 0.075), 0.25, 0.42))
	for z in [-1.65, 1.65]:
		_box(self, Vector3(0, 0.065, z), Vector3(5.55, 0.025, 0.045), _material(Color(0.48, 0.29, 0.14), 0.7, 0.25))
	for x in [-2.65, 2.65]:
		_box(self, Vector3(x, 0.065, 0), Vector3(0.045, 0.025, 3.35), _material(Color(0.48, 0.29, 0.14), 0.7, 0.25))
	menu_title = Label3D.new()
	menu_title.text = "ULTIMA JUGADA"
	menu_title.position = Vector3(0, 3.45, -1.5)
	menu_title.font_size = 112
	menu_title.pixel_size = 0.0045
	menu_title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	menu_title.modulate = Color(0.45, 1.0, 0.84)
	add_child(menu_title)
	var token := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.20
	sphere.height = 0.40
	token.mesh = sphere
	token.position = Vector3(0, 0.16, 0)
	var token_mat := StandardMaterial3D.new()
	token_mat.albedo_color = Color(0.24, 0.82, 0.72)
	token_mat.metallic = 0.55
	token_mat.roughness = 0.22
	token.material_override = token_mat
	add_child(token)
	item_root = Node3D.new()
	add_child(item_root)
	character_opponent = _make_character("RIVAL", Color(0.78, 0.35, 0.42), Vector3(0, 0, -2.25), 0.0)
	_build_first_person_hands()
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.55
	add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-3.2, 4.2, 1.0)
	fill.light_color = Color(0.18, 0.72, 0.82)
	fill.light_energy = 2.0
	fill.omni_range = 9.0
	add_child(fill)
	var warm := OmniLight3D.new()
	warm.position = Vector3(3.0, 3.0, -2.0)
	warm.light_color = Color(1.0, 0.48, 0.22)
	warm.light_energy = 1.5
	warm.omni_range = 7.0
	add_child(warm)



func _material(color: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = rough
	return m

func _box(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	part.mesh = mesh
	part.position = at
	part.material_override = material
	parent.add_child(part)
	return part

func _build_table_screen() -> void:
	var frame := _material(Color(0.02, 0.03, 0.045), 0.65, 0.22)
	_box(self, Vector3(0, 1.45, -1.15), Vector3(2.7, 1.25, 0.16), frame)
	_box(self, Vector3(0, 1.45, -1.055), Vector3(2.48, 1.02, 0.025), _material(Color(0.025, 0.14, 0.16), 0.25, 0.25))
	_box(self, Vector3(0, 0.62, -1.15), Vector3(0.18, 0.55, 0.18), frame)
	_box(self, Vector3(0, 0.34, -1.15), Vector3(0.9, 0.08, 0.55), frame)
	screen_label = Label3D.new()
	screen_label.position = Vector3(0, 1.48, -1.02)
	screen_label.font_size = 64
	screen_label.pixel_size = 0.006
	screen_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	screen_label.modulate = Color(0.45, 1.0, 0.83)
	screen_label.text = "ÚLTIMA JUGADA"
	add_child(screen_label)

func _show_item(index: int) -> void:
	for child in item_root.get_children():
		child.queue_free()
	var colors := [Color(0.25, 0.85, 0.95), Color(0.3, 0.95, 0.6), Color(0.8, 0.55, 1.0), Color(1.0, 0.75, 0.25), Color(0.65, 0.72, 0.82)]
	var item := MeshInstance3D.new()
	if index == 0:
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.48, 0.68, 0.22)
		item.mesh = mesh
	elif index == 1:
		var mesh := SphereMesh.new()
		mesh.radius = 0.38
		mesh.height = 0.76
		item.mesh = mesh
	elif index == 2:
		var mesh := PrismMesh.new()
		mesh.size = Vector3(0.65, 0.75, 0.55)
		item.mesh = mesh
	elif index == 3:
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.38
		mesh.bottom_radius = 0.38
		mesh.height = 0.18
		item.mesh = mesh
	else:
		var mesh := TorusMesh.new()
		mesh.inner_radius = 0.2
		mesh.outer_radius = 0.42
		item.mesh = mesh
	item.position = Vector3(0, 0.28, 0.15)
	item.material_override = _material(colors[index], 0.45, 0.2)
	item.scale = Vector3(0.15, 0.15, 0.15)
	item_root.add_child(item)
	var appear := create_tween()
	appear.tween_property(item, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	item_visual = item
	var tag := Label3D.new()
	tag.text = ["BATERÍA", "ESCUDO", "CRISTAL", "RELOJ", "NUBE"][index]
	tag.position = Vector3(0, 0.85, 0.15)
	tag.font_size = 42
	tag.pixel_size = 0.006
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate = colors[index]
	item_root.add_child(tag)

func _build_first_person_hands() -> void:
	hands_root = Node3D.new()
	add_child(hands_root)
	var sleeve_mat := _material(Color(0.035, 0.075, 0.12), 0.12, 0.72)
	var skin_mat := _material(Color(0.72, 0.49, 0.36), 0.0, 0.82)
	for side in [-1.0, 1.0]:
		var forearm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.16
		arm_mesh.height = 0.92
		forearm.mesh = arm_mesh
		forearm.position = Vector3(side * 0.62, 0.23, 1.58)
		forearm.rotation.x = PI / 2.0
		forearm.material_override = sleeve_mat
		hands_root.add_child(forearm)
		var hand := MeshInstance3D.new()
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.19
		hand_mesh.height = 0.26
		hand.mesh = hand_mesh
		hand.position = Vector3(side * 0.62, 0.30, 1.08)
		hand.scale = Vector3(1.0, 0.72, 1.25)
		hand.material_override = skin_mat
		hands_root.add_child(hand)
		for finger in range(4):
			var digit := MeshInstance3D.new()
			var digit_mesh := CapsuleMesh.new()
			digit_mesh.radius = 0.045
			digit_mesh.height = 0.22
			digit.mesh = digit_mesh
			digit.position = Vector3(side * 0.62 + (float(finger) - 1.5) * 0.075, 0.28, 0.88)
			digit.rotation.x = PI / 2.0
			digit.material_override = skin_mat
			hands_root.add_child(digit)

func _make_character(character_name: String, outfit_color: Color, position_3d: Vector3, facing: float) -> Node3D:
	var root := Node3D.new()
	root.position = position_3d
	root.rotation.y = facing
	add_child(root)
	var outfit := StandardMaterial3D.new()
	outfit.albedo_color = outfit_color
	outfit.metallic = 0.18
	outfit.roughness = 0.62
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.78, 0.58, 0.43)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.055, 0.07, 0.10)
	_add_capsule(root, Vector3(0, 1.12, 0), 0.38, 1.15, outfit)
	_add_sphere(root, Vector3(0, 2.0, 0), 0.34, skin)
	_add_sphere(root, Vector3(0, 2.18, -0.06), 0.35, dark)
	_add_sphere(root, Vector3(0, 1.96, 0.29), 0.045, dark)
	_add_sphere(root, Vector3(0, 2.08, 0.27), 0.075, dark)
	_add_capsule(root, Vector3(-0.48, 1.22, 0), 0.13, 0.9, outfit)
	_add_capsule(root, Vector3(0.48, 1.22, 0), 0.13, 0.9, outfit)
	_add_capsule(root, Vector3(-0.2, 0.38, 0), 0.16, 0.82, dark)
	_add_capsule(root, Vector3(0.2, 0.38, 0), 0.16, 0.82, dark)
	_box(root, Vector3(0, 1.62, 0.29), Vector3(0.24, 0.06, 0.04), _material(Color(0.78, 0.68, 0.48), 0.7, 0.25))
	var name_tag := Label3D.new()
	name_tag.text = character_name
	name_tag.position = Vector3(0, 2.55, 0)
	name_tag.font_size = 48
	name_tag.pixel_size = 0.005
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.modulate = outfit_color.lightened(0.35)
	root.add_child(name_tag)
	return root

func _add_capsule(parent: Node3D, at: Vector3, radius_value: float, height_value: float, material: Material) -> void:
	var part := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = radius_value
	shape.height = height_value
	part.mesh = shape
	part.position = at
	part.material_override = material
	parent.add_child(part)

func _add_sphere(parent: Node3D, at: Vector3, radius_value: float, material: Material) -> void:
	var part := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = radius_value
	shape.height = radius_value * 2.0
	part.mesh = shape
	part.position = at
	part.material_override = material
	parent.add_child(part)

func _process(delta: float) -> void:
	idle_time += delta
	if is_instance_valid(character_opponent):
		character_opponent.position.y = sin(idle_time * 1.8 + 1.2) * 0.035
	if is_instance_valid(item_visual):
		item_visual.rotation.y += delta * 0.75
		item_visual.position.y = 0.28 + sin(idle_time * 2.2) * 0.06

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui)

	var top_panel := PanelContainer.new()
	top_panel.anchor_left = 0.045
	top_panel.anchor_right = 0.955
	top_panel.anchor_top = 0.025
	top_panel.anchor_bottom = 0.18
	top_panel.offset_left = 0
	top_panel.offset_right = 0
	top_panel.offset_top = 0
	top_panel.offset_bottom = 0
	var top_style := StyleBoxFlat.new()
	top_style.bg_color = Color(0.012, 0.022, 0.035, 0.88)
	top_style.border_color = Color(0.24, 0.72, 0.68, 0.75)
	top_style.set_border_width_all(1)
	top_style.set_corner_radius_all(16)
	top_style.content_margin_left = 16
	top_style.content_margin_right = 16
	top_style.content_margin_top = 10
	top_style.content_margin_bottom = 10
	top_panel.add_theme_stylebox_override("panel", top_style)
	ui.add_child(top_panel)

	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 3)
	top_panel.add_child(info)

	var title := Label.new()
	title.text = "ÚLTIMA JUGADA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color(0.42, 0.95, 0.83))
	info.add_child(title)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 19)
	status_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	info.add_child(status_label)

	energy_label = Label.new()
	energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	energy_label.add_theme_font_size_override("font_size", 17)
	energy_label.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
	info.add_child(energy_label)

	round_label = Label.new()
	round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	round_label.add_theme_font_size_override("font_size", 13)
	round_label.add_theme_color_override("font_color", Color(0.68, 0.75, 0.84))
	info.add_child(round_label)

	log_label = Label.new()
	log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.add_theme_font_size_override("font_size", 13)
	log_label.add_theme_color_override("font_color", Color(0.9, 0.83, 0.66))
	info.add_child(log_label)

	var bottom_panel := PanelContainer.new()
	bottom_panel.anchor_left = 0.045
	bottom_panel.anchor_right = 0.955
	bottom_panel.anchor_top = 0.83
	bottom_panel.anchor_bottom = 0.965
	bottom_panel.offset_left = 0
	bottom_panel.offset_right = 0
	bottom_panel.offset_top = 0
	bottom_panel.offset_bottom = 0
	var bottom_style := StyleBoxFlat.new()
	bottom_style.bg_color = Color(0.012, 0.022, 0.035, 0.91)
	bottom_style.border_color = Color(0.48, 0.31, 0.16, 0.85)
	bottom_style.set_border_width_all(1)
	bottom_style.set_corner_radius_all(18)
	bottom_style.content_margin_left = 12
	bottom_style.content_margin_right = 12
	bottom_style.content_margin_top = 10
	bottom_style.content_margin_bottom = 10
	bottom_panel.add_theme_stylebox_override("panel", bottom_style)
	ui.add_child(bottom_panel)

	var controls := VBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	controls.add_theme_constant_override("separation", 8)
	bottom_panel.add_child(controls)

	mode_button = Button.new()
	mode_button.custom_minimum_size.y = 54
	mode_button.pressed.connect(_start_ai)
	controls.add_child(mode_button)

	action_button = Button.new()
	action_button.custom_minimum_size.y = 54
	action_button.pressed.connect(_start_local)
	controls.add_child(action_button)

func _style_button(button: Button) -> void:
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color(0.04, 0.07, 0.10))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.42, 0.95, 0.83)
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)

func _show_menu() -> void:
	game_active = false
	status_label.text = "ELEGÍ TU PARTIDA"
	energy_label.hide()
	round_label.hide()
	log_label.hide()
	if is_instance_valid(menu_title):
		menu_title.show()
	mode_button.show()
	action_button.show()
	mode_button.text = "▶  JUGAR CONTRA IA"
	action_button.text = "♟  2 JUGADORES"
	_style_button(mode_button)
	_style_button(action_button)

func _start_ai() -> void:
	mode = "ai"
	_start_game()

func _start_local() -> void:
	mode = "local"
	_start_game()

func _start_game() -> void:
	energy = [START_ENERGY, START_ENERGY]
	shield = [false, false]
	_show_item(0)
	current_player = 0
	round_number = 1
	game_active = true
	busy = false
	energy_label.show()
	round_label.show()
	log_label.show()
	if is_instance_valid(menu_title):
		menu_title.hide()
	mode_button.hide()
	mode_button.disabled = true
	action_button.text = "✦  REVELAR OBJETO"
	if action_button.pressed.is_connected(_start_local):
		action_button.pressed.disconnect(_start_local)
	if action_button.pressed.is_connected(_start_ai):
		action_button.pressed.disconnect(_start_ai)
	if not action_button.pressed.is_connected(_take_turn):
		action_button.pressed.connect(_take_turn)
	log_label.text = "La partida comenzó. Elegí cuándo arriesgar."
	_update_ui()

func _take_turn() -> void:
	if not game_active or busy:
		return
	busy = true
	action_button.disabled = true
	var actor := current_player
	_animate_turn(actor)
	_apply_draw(actor)
	if not game_active:
		busy = false
		return
	if mode == "ai":
		current_player = 1
		_update_ui()
		await get_tree().create_timer(0.8).timeout
		if game_active:
			_apply_draw(1)
			if game_active:
				current_player = 0
				_update_ui()
	else:
		current_player = 1 - current_player
		_update_ui()
	busy = false
	action_button.disabled = false

func _animate_turn(actor: int) -> void:
	var target := hands_root if actor == 0 else character_opponent
	if is_instance_valid(target):
		var original := target.position
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		var reach := original.z - 0.48 if actor == 0 else original.z - 0.35
		tween.tween_property(target, "position:z", reach, 0.24)
		tween.tween_property(target, "position:z", original.z, 0.32)

func _apply_draw(actor: int) -> void:
	var index := randi_range(0, 4)
	_show_item(index)
	var names := ["BATERÍA", "ESCUDO", "CRISTAL", "RELOJ", "NUBE"]
	var message := ""
	match index:
		0:
			energy[actor] = mini(5, energy[actor] + 1)
			message = "Recuperás 1 energía."
		1:
			shield[actor] = true
			message = "Bloquea tu próxima pérdida."
		2:
			energy[actor] = mini(5, energy[actor] + 2)
			message = "Recuperás 2 energías."
		3:
			energy[actor] = mini(5, energy[actor] + 1)
			message = "El reloj te da tiempo: +1 energía."
		4:
			if shield[actor]:
				shield[actor] = false
				message = "Tu escudo bloqueó la nube."
			else:
				energy[actor] = maxi(0, energy[actor] - 1)
				message = "Perdés 1 energía."
	log_label.text = "Jugador %d encontró %s. %s" % [actor + 1, names[index], message]
	round_number += 1
	if energy[actor] <= 0:
		game_active = false
		status_label.text = "¡Gana %s!" % ("Jugador 2" if actor == 0 else "Jugador 1")
		round_label.text = "Partida finalizada"
		action_button.text = "VOLVER AL MENÚ"
		if action_button.pressed.is_connected(_take_turn):
			action_button.pressed.disconnect(_take_turn)
		action_button.pressed.connect(_return_menu)
	_update_ui()

func _return_menu() -> void:
	if action_button.pressed.is_connected(_return_menu):
		action_button.pressed.disconnect(_return_menu)
	if not action_button.pressed.is_connected(_start_local):
		action_button.pressed.connect(_start_local)
	mode_button.disabled = false
	_show_menu()

func _update_ui() -> void:
	if not game_active:
		energy_label.text = _energy_text()
		if is_instance_valid(screen_label):
			screen_label.text = "J1  %d   |   J2  %d\\nLISTOS" % [energy[0], energy[1]]
		return
	status_label.text = "Turno: %s" % ("TUYO" if mode == "ai" and current_player == 0 else ("IA" if mode == "ai" else "JUGADOR %d" % (current_player + 1)))
	energy_label.text = _energy_text()
	round_label.text = "RONDA %d  ·  %s" % [round_number, "IA" if mode == "ai" else "LOCAL"]
	if is_instance_valid(screen_label):
		screen_label.text = "J1  %d   |   J2  %d\\nRONDA %d" % [energy[0], energy[1], round_number]

func _energy_text() -> String:
	return "◆ %d     VS     %d ◆" % [energy[0], energy[1]]
