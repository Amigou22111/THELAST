extends CharacterBody3D

const SPEED := 4.0
const LOOK_SENSITIVITY := 0.0025
var gravity := 18.0
var camera_pivot: Node3D
var camera: Camera3D
var flashlight_node: SpotLight3D
var flashlight_available := false
var flashlight_on := false
var noclip := false
var fly_mode := false
var god_mode := false
var look_touch_id := -1
var touch_look_delta := Vector2.ZERO
var touch_move := Vector2.ZERO
var move_buttons := {}
var hud_layer: CanvasLayer
var interact_button: Button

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
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 78
	camera_pivot.add_child(camera)

	flashlight_node = SpotLight3D.new()
	flashlight_node.light_energy = 2.2
	flashlight_node.spot_range = 18
	flashlight_node.spot_angle = 34
	flashlight_node.visible = false
	camera.add_child(flashlight_node)
	_build_touch_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventScreenDrag:
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.35:
			_rotate_view(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_view(delta: Vector2) -> void:
	rotate_y(-delta.x * LOOK_SENSITIVITY)
	camera_pivot.rotate_x(-delta.y * LOOK_SENSITIVITY)
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-82), deg_to_rad(82))

func _physics_process(delta: float) -> void:
	var input_dir := Vector2(
		float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left")),
		float(Input.is_action_pressed("move_back")) - float(Input.is_action_pressed("move_forward"))
	)
	if touch_move.length() > 0.1:
		input_dir = touch_move
	input_dir = input_dir.normalized()
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if noclip:
		var vertical := float(Input.is_key_pressed(KEY_SPACE)) - float(Input.is_key_pressed(KEY_CTRL))
		var fly_direction := direction + Vector3.UP * vertical
		global_position += fly_direction * (SPEED * 2.2) * delta
		velocity = Vector3.ZERO
		return

	if not is_on_floor() and not fly_mode:
		velocity.y -= gravity * delta
	elif fly_mode:
		velocity.y = 0

	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	if fly_mode:
		velocity.y = (float(Input.is_key_pressed(KEY_SPACE)) - float(Input.is_key_pressed(KEY_CTRL))) * SPEED
	move_and_slide()

	if Input.is_action_just_pressed("interact"):
		_interact()
	if Input.is_action_just_pressed("flashlight"):
		toggle_flashlight()

func _build_touch_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 5
	add_child(hud_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	hud_layer.add_child(root)

	var labels := [
		["W", Vector2(92, -164), Vector2(58, 58), Vector2(0, -1)],
		["A", Vector2(28, -98), Vector2(58, 58), Vector2(-1, 0)],
		["S", Vector2(92, -98), Vector2(58, 58), Vector2(0, 1)],
		["D", Vector2(156, -98), Vector2(58, 58), Vector2(1, 0)]
	]
	for entry in labels:
		var b := Button.new()
		b.text = entry[0]
		b.position = Vector2(24, get_viewport().get_visible_rect().size.y - 24) + entry[1]
		b.size = entry[2]
		b.modulate = Color(0.8, 0.86, 0.9, 0.78)
		root.add_child(b)
		var vec: Vector2 = entry[3]
		b.button_down.connect(func(): move_buttons[b] = vec)
		b.button_up.connect(func(): move_buttons.erase(b))
		b.mouse_exited.connect(func(): move_buttons.erase(b))

	var use_btn := Button.new()
	use_btn.text = "USE"
	use_btn.position = Vector2(-132, -94)
	use_btn.size = Vector2(108, 64)
	use_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	root.add_child(use_btn)
	use_btn.pressed.connect(_interact)

	var light_btn := Button.new()
	light_btn.text = "LIGHT"
	light_btn.position = Vector2(-132, -166)
	light_btn.size = Vector2(108, 58)
	light_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	root.add_child(light_btn)
	light_btn.pressed.connect(toggle_flashlight)

func _process(_delta: float) -> void:
	touch_move = Vector2.ZERO
	for key in move_buttons:
		touch_move += move_buttons[key]
	touch_move = touch_move.limit_length(1.0)

func _interact() -> void:
	var from := camera.global_position
	var to := from + -camera.global_transform.basis.z * 2.8
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("collect"):
		hit.collider.collect(self)

func set_flashlight_available(value: bool) -> void:
	flashlight_available = value
	if value:
		toggle_flashlight()

func toggle_flashlight() -> void:
	if flashlight_available:
		flashlight_on = not flashlight_on
		flashlight_node.visible = flashlight_on

func set_noclip(value: bool) -> void:
	noclip = value
	for child in get_children():
		if child is CollisionShape3D:
			child.disabled = value

func teleport_to(pos: Vector3) -> void:
	global_position = pos

func heal() -> void:
	god_mode = true
