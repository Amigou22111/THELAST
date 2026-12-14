extends CharacterBody3D

const WALK_SPEED := 3.8
const NOCLIP_SPEED := 7.0
var look_sensitivity := 0.0025
var gravity := 18.0
var camera_pivot: Node3D
var camera: Camera3D
var flashlight_node: SpotLight3D
var flashlight_available := false
var flashlight_on := false
var noise_maker_available := false
var noise_cooldown := 0.0
var noclip := false
var fly_mode := false
var god_mode := false
var speed_multiplier := 1.0
var touch_move := Vector2.ZERO
var touch_vertical_up := false
var touch_vertical_down := false
var vertical_buttons: Array[Button] = []
var move_buttons: Dictionary = {}
var joystick_active := false
var joystick_touch_index := -1
var interact_cooldown := 0.0
var bob_time := 0.0
var camera_base_y := 1.55

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.7
	capsule.shape = shape
	capsule.position.y = 0.85
	add_child(capsule)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = camera_base_y
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 78.0
	camera_pivot.add_child(camera)

	flashlight_node = SpotLight3D.new()
	flashlight_node.light_energy = 2.2
	flashlight_node.spot_range = 18.0
	flashlight_node.spot_angle = 34.0
	flashlight_node.visible = false
	camera.add_child(flashlight_node)
	_build_touch_hud_v2()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventScreenDrag:
		# Camera look is restricted to the right half so joystick drags never rotate the view.
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.5:
			_rotate_view(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_view(delta: Vector2) -> void:
	rotate_y(-delta.x * look_sensitivity)
	camera_pivot.rotate_x(-delta.y * look_sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-82.0), deg_to_rad(82.0))

func _physics_process(delta: float) -> void:
	interact_cooldown = maxf(0.0, interact_cooldown - delta)
	noise_cooldown = maxf(0.0, noise_cooldown - delta)
	var input_dir := Vector2(
		float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left")),
		float(Input.is_action_pressed("move_back")) - float(Input.is_action_pressed("move_forward"))
	)
	if touch_move.length() > 0.1:
		input_dir = touch_move
	input_dir = input_dir.normalized()
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	var vertical := float(Input.is_key_pressed(KEY_SPACE)) - float(Input.is_key_pressed(KEY_CTRL))
	vertical += float(touch_vertical_up) - float(touch_vertical_down)
	vertical = clampf(vertical, -1.0, 1.0)

	if noclip:
		var fly_direction := direction + Vector3.UP * vertical
		global_position += fly_direction.normalized() * NOCLIP_SPEED * speed_multiplier * delta
		velocity = Vector3.ZERO
		return

	if not is_on_floor() and not fly_mode:
		velocity.y -= gravity * delta
	elif fly_mode:
		velocity.y = 0.0

	var sprinting := Input.is_key_pressed(KEY_SHIFT) and direction.length() > 0.1
	var current_speed := WALK_SPEED * speed_multiplier * (1.45 if sprinting else 1.0)
	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	if fly_mode:
		velocity.y = vertical * WALK_SPEED * speed_multiplier
	move_and_slide()
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if horizontal_speed > 0.15 and is_on_floor():
		bob_time += delta * (13.0 if sprinting else 9.0)
		camera_pivot.position.y = lerpf(camera_pivot.position.y, camera_base_y + sin(bob_time) * (0.075 if sprinting else 0.045), delta * 10.0)
	else:
		camera_pivot.position.y = lerpf(camera_pivot.position.y, camera_base_y, delta * 8.0)

	if Input.is_action_just_pressed("interact") and interact_cooldown <= 0.0:
		_interact()
	if Input.is_action_just_pressed("flashlight"):
		toggle_flashlight()
	if Input.is_key_pressed(KEY_Q) and noise_cooldown <= 0.0:
		_use_noise_maker()

func _build_touch_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)

	var labels := [
		["W", Vector2(86, -154), Vector2(56, 56), Vector2(0, -1)],
		["A", Vector2(26, -94), Vector2(56, 56), Vector2(-1, 0)],
		["S", Vector2(86, -94), Vector2(56, 56), Vector2(0, 1)],
		["D", Vector2(146, -94), Vector2(56, 56), Vector2(1, 0)]
	]
	for entry in labels:
		var button := Button.new()
		button.text = entry[0]
		button.size = entry[2]
		button.position = Vector2(24, get_viewport().get_visible_rect().size.y - 24) + entry[1]
		button.modulate = Color(0.8, 0.86, 0.9, 0.78)
		button.focus_mode = Control.FOCUS_NONE
		root.add_child(button)
		var direction: Vector2 = entry[3]
		button.button_down.connect(_set_move_button.bind(button, direction))
		button.button_up.connect(_clear_move_button.bind(button))
		button.mouse_exited.connect(_clear_move_button.bind(button))

	var use_btn := Button.new()
	use_btn.text = "USE"
	use_btn.size = Vector2(100, 58)
	use_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	use_btn.position = Vector2(-116, -82)
	use_btn.focus_mode = Control.FOCUS_NONE
	root.add_child(use_btn)
	use_btn.pressed.connect(_interact)

	var light_btn := Button.new()
	light_btn.text = "LIGHT"
	light_btn.size = Vector2(100, 52)
	light_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	light_btn.position = Vector2(-116, -146)
	light_btn.focus_mode = Control.FOCUS_NONE
	root.add_child(light_btn)
	light_btn.pressed.connect(toggle_flashlight)

	var distract_btn := Button.new()
	distract_btn.text = "DISTRACT"
	distract_btn.size = Vector2(100, 52)
	distract_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	distract_btn.position = Vector2(-116, -208)
	distract_btn.focus_mode = Control.FOCUS_NONE
	distract_btn.disabled = true
	root.add_child(distract_btn)
	distract_btn.pressed.connect(_use_noise_maker)
	set_meta("noise_button_path", get_path_to(distract_btn))

	var up_btn := Button.new()
	up_btn.text = "UP"
	up_btn.position = Vector2(220, get_viewport().get_visible_rect().size.y - 150)
	up_btn.size = Vector2(58, 58)
	up_btn.disabled = true
	up_btn.focus_mode = Control.FOCUS_NONE
	root.add_child(up_btn)
	up_btn.button_down.connect(func(): touch_vertical_up = true)
	up_btn.button_up.connect(func(): touch_vertical_up = false)
	up_btn.mouse_exited.connect(func(): touch_vertical_up = false)
	vertical_buttons.append(up_btn)

	var down_btn := Button.new()
	down_btn.text = "DOWN"
	down_btn.position = Vector2(220, get_viewport().get_visible_rect().size.y - 84)
	down_btn.size = Vector2(58, 58)
	down_btn.disabled = true
	down_btn.focus_mode = Control.FOCUS_NONE
	root.add_child(down_btn)
	down_btn.button_down.connect(func(): touch_vertical_down = true)
	down_btn.button_up.connect(func(): touch_vertical_down = false)
	down_btn.mouse_exited.connect(func(): touch_vertical_down = false)
	vertical_buttons.append(down_btn)

func _set_move_button(button: Button, direction: Vector2) -> void:
	move_buttons[button.get_instance_id()] = direction

func _clear_move_button(button: Button) -> void:
	move_buttons.erase(button.get_instance_id())

func _process(_delta: float) -> void:
	# touch_move is driven by the analog joystick; do not overwrite it here.
	pass

func _interact() -> void:
	if interact_cooldown > 0.0:
		return
	interact_cooldown = 0.2
	var from := camera.global_position
	var to := from + -camera.global_transform.basis.z * 3.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	query.collision_mask = 2
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider and collider.has_method("collect"):
			collider.call("collect", self)

func set_noise_maker_available(value: bool) -> void:
	noise_maker_available = value
	var button_path: NodePath = get_meta("noise_button_path", NodePath())
	var button := get_node_or_null(button_path) as Button
	if button:
		button.disabled = not value

func _use_noise_maker() -> void:
	if not noise_maker_available or noise_cooldown > 0.0:
		return
	var enemy := get_tree().current_scene.get_node_or_null("THE_HOST")
	if enemy:
		var lure_position := global_position + -global_transform.basis.z * 7.0
		lure_position.x = clampf(lure_position.x, -10.0, 10.0)
		lure_position.z = clampf(lure_position.z, -10.0, 10.0)
		enemy.call("investigate_noise", lure_position, 5.0)
		noise_cooldown = 10.0

func set_flashlight_available(value: bool) -> void:
	flashlight_available = value
	if not value:
		flashlight_on = false
		flashlight_node.visible = false

func toggle_flashlight() -> void:
	if flashlight_available:
		flashlight_on = not flashlight_on
		flashlight_node.visible = flashlight_on

func set_noclip(value: bool) -> void:
	noclip = value
	_update_vertical_controls()
	var capsule := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if capsule:
		capsule.disabled = value
	velocity = Vector3.ZERO

func set_fly_mode(value: bool) -> void:
	fly_mode = value
	_update_vertical_controls()

func _update_vertical_controls() -> void:
	for button in vertical_buttons:
		button.disabled = not (noclip or fly_mode)

func teleport_to(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO

func set_god_mode(value: bool) -> void:
	god_mode = value

func set_speed_multiplier(value: float) -> void:
	speed_multiplier = clampf(value, 0.5, 3.0)

func _build_touch_hud_v2() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var base := Panel.new()
	base.position = Vector2(28, -190)
	base.size = Vector2(164, 164)
	base.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.08, 0.10, 0.12, 0.48)
	bs.border_color = Color(0.8, 0.88, 0.9, 0.8)
	bs.set_border_width_all(2)
	bs.corner_radius_top_left = 82
	bs.corner_radius_top_right = 82
	bs.corner_radius_bottom_left = 82
	bs.corner_radius_bottom_right = 82
	base.add_theme_stylebox_override("panel", bs)
	root.add_child(base)
	var knob := Panel.new()
	knob.name = "Knob"
	knob.position = Vector2(52, 52)
	knob.size = Vector2(60, 60)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ks := StyleBoxFlat.new()
	ks.bg_color = Color(0.76, 0.84, 0.86, 0.9)
	ks.corner_radius_top_left = 30
	ks.corner_radius_top_right = 30
	ks.corner_radius_bottom_left = 30
	ks.corner_radius_bottom_right = 30
	knob.add_theme_stylebox_override("panel", ks)
	base.add_child(knob)
	set_meta("joystick_knob", knob.get_path())
	_add_game_button(root, "USE", Vector2(-116, -82), Vector2(96, 58), _interact)
	_add_game_button(root, "LIGHT", Vector2(-116, -148), Vector2(96, 54), toggle_flashlight)
	var noise := _add_game_button(root, "NOISE", Vector2(-116, -210), Vector2(96, 52), _use_noise_maker)
	noise.disabled = true
	set_meta("noise_button_path", get_path_to(noise))
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.size = Vector2(52, 46)
	pause.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause.position = Vector2(-68, 16)
	pause.focus_mode = Control.FOCUS_NONE
	root.add_child(pause)
	pause.pressed.connect(_open_pause_menu)
	var up := _add_game_button(root, "UP", Vector2(0, -150), Vector2(58, 52), func(): touch_vertical_up = true)
	up.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	up.position = Vector2(205, -150)
	up.disabled = true
	up.button_up.connect(func(): touch_vertical_up = false)
	vertical_buttons.append(up)
	var down := _add_game_button(root, "DOWN", Vector2(0, -88), Vector2(58, 52), func(): touch_vertical_down = true)
	down.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	down.position = Vector2(205, -88)
	down.disabled = true
	down.button_up.connect(func(): touch_vertical_down = false)
	vertical_buttons.append(down)

func _add_game_button(root: Control, label: String, offset: Vector2, button_size: Vector2, action: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.size = button_size
	button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	button.position = offset
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 15)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.09, 0.11, 0.78)
	style.border_color = Color(0.76, 0.84, 0.86, 0.8)
	style.set_border_width_all(1)
	style.corner_radius_top_left = 13
	style.corner_radius_top_right = 13
	style.corner_radius_bottom_left = 13
	style.corner_radius_bottom_right = 13
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	button.add_theme_stylebox_override("disabled", style)
	root.add_child(button)
	button.pressed.connect(action)
	return button

func _input(event: InputEvent) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var joystick_center := Vector2(110.0, viewport_size.y - 108.0)
	if event is InputEventScreenTouch:
		if event.pressed and event.position.distance_to(joystick_center) <= 92.0 and not joystick_active:
			joystick_active = true
			joystick_touch_index = event.index
			_update_joystick(event.position)
		elif not event.pressed and event.index == joystick_touch_index:
			joystick_active = false
			joystick_touch_index = -1
			touch_move = Vector2.ZERO
			_reset_joystick_knob()
	elif event is InputEventScreenDrag and event.index == joystick_touch_index:
		_update_joystick(event.position)

func _update_joystick(screen_position: Vector2) -> void:
	var size := get_viewport().get_visible_rect().size
	var center := Vector2(110, size.y - 108)
	touch_move = (screen_position - center).limit_length(62.0) / 62.0
	var knob := get_node_or_null(get_meta("joystick_knob", NodePath())) as Control
	if knob:
		knob.position = Vector2(52, 52) + touch_move * 34.0

func _reset_joystick_knob() -> void:
	var knob := get_node_or_null(get_meta("joystick_knob", NodePath())) as Control
	if knob:
		knob.position = Vector2(52, 52)

func set_look_sensitivity(value: float) -> void:
	look_sensitivity = clampf(value, 0.001, 0.006)

func _open_pause_menu() -> void:
	var scene := get_tree().current_scene
	if scene and scene.has_method("open_settings"):
		scene.call("open_settings")
