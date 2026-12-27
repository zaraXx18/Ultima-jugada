extends Node3D

const START_ENERGY := 3
var energy := [START_ENERGY, START_ENERGY]
var current_player := 0
var mode := "ai"
var round_number := 1
var game_active := false
var busy := false
var ui: Control
var status_label: Label
var energy_label: Label
var round_label: Label
var action_button: Button
var mode_button: Button
var log_label: Label
var character_player: Node3D
var character_opponent: Node3D
var idle_time := 0.0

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
	env.ambient_light_energy = 0.8
	environment.environment = env
	add_child(environment)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.6, 8.5)
	camera.rotation_degrees = Vector3(-28, 0, 0)
	camera.current = true
	add_child(camera)
	var table := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 3.4
	cylinder.bottom_radius = 3.4
	cylinder.height = 0.35
	table.mesh = cylinder
	table.position = Vector3(0, -0.35, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.10, 0.16, 0.22)
	mat.metallic = 0.35
	mat.roughness = 0.42
	table.material_override = mat
	add_child(table)
	var token := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.48
	sphere.height = 0.96
	token.mesh = sphere
	token.position = Vector3(0, 0.35, 0)
	var token_mat := StandardMaterial3D.new()
	token_mat.albedo_color = Color(0.24, 0.82, 0.72)
	token_mat.metallic = 0.55
	token_mat.roughness = 0.22
	token.material_override = token_mat
	add_child(token)
	character_opponent = _make_character("RIVAL", Color(0.78, 0.35, 0.42), Vector3(0, 0, -2.25), 0.0)
	character_player = _make_character("JUGADOR", Color(0.24, 0.72, 0.88), Vector3(0, 0, 2.25), PI)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.25
	add_child(light)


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
	_add_sphere(root, Vector3(0, 2.08, 0.27), 0.075, dark)
	_add_capsule(root, Vector3(-0.48, 1.22, 0), 0.13, 0.9, outfit)
	_add_capsule(root, Vector3(0.48, 1.22, 0), 0.13, 0.9, outfit)
	_add_capsule(root, Vector3(-0.2, 0.38, 0), 0.16, 0.82, dark)
	_add_capsule(root, Vector3(0.2, 0.38, 0), 0.16, 0.82, dark)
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
	if is_instance_valid(character_player):
		character_player.position.y = sin(idle_time * 1.8) * 0.035
	if is_instance_valid(character_opponent):
		character_opponent.position.y = sin(idle_time * 1.8 + 1.2) * 0.035

func _build_ui() -> void:
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(ui)
	var bg := ColorRect.new()
	bg.color = Color(0.015, 0.022, 0.04, 0.82)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(bg)
	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 34
	layout.offset_top = 36
	layout.offset_right = -34
	layout.offset_bottom = -38
	layout.add_theme_constant_override("separation", 18)
	ui.add_child(layout)
	var title := Label.new()
	title.text = "ÚLTIMA JUGADA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color(0.42, 0.95, 0.83))
	layout.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "EL AZAR NO DECIDE TODO"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	layout.add_child(subtitle)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 250
	layout.add_child(spacer)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 23)
	layout.add_child(status_label)
	energy_label = Label.new()
	energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	energy_label.add_theme_font_size_override("font_size", 20)
	layout.add_child(energy_label)
	round_label = Label.new()
	round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	round_label.add_theme_font_size_override("font_size", 16)
	layout.add_child(round_label)
	log_label = Label.new()
	log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.add_theme_font_size_override("font_size", 16)
	layout.add_child(log_label)
	var bottom_spacer := Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(bottom_spacer)
	mode_button = Button.new()
	mode_button.custom_minimum_size.y = 64
	mode_button.pressed.connect(_start_ai)
	layout.add_child(mode_button)
	action_button = Button.new()
	action_button.custom_minimum_size.y = 64
	action_button.pressed.connect(_start_local)
	layout.add_child(action_button)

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
	status_label.text = "Una ficha puede cambiarlo todo."
	energy_label.text = "3 puntos de energía por jugador"
	round_label.text = "Elegí cómo querés jugar"
	log_label.text = "Probá tu estrategia y administrá tu energía."
	mode_button.show()
	action_button.show()
	mode_button.text = "JUGAR CONTRA LA IA"
	action_button.text = "DOS JUGADORES"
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
	current_player = 0
	round_number = 1
	game_active = true
	busy = false
	mode_button.hide()
	mode_button.disabled = true
	action_button.text = "REVELAR FICHA"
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

func _apply_draw(actor: int) -> void:
	if randi_range(0, 99) < 42:
		energy[actor] = mini(START_ENERGY + 1, energy[actor] + 1)
		log_label.text = "Jugador %d: ficha de impulso. +1 energía." % (actor + 1)
	else:
		energy[actor] = maxi(0, energy[actor] - 1)
		log_label.text = "Jugador %d: ficha de sombra. -1 energía." % (actor + 1)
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
		return
	status_label.text = "Turno: %s" % ("TUYO" if mode == "ai" and current_player == 0 else ("IA" if mode == "ai" else "JUGADOR %d" % (current_player + 1)))
	energy_label.text = _energy_text()
	round_label.text = "Ronda %d  •  Modo: %s" % [round_number, "IA" if mode == "ai" else "LOCAL"]

func _energy_text() -> String:
	return "Jugador 1: %d energía     Jugador 2: %d energía" % [energy[0], energy[1]]
