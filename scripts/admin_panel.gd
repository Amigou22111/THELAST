extends Control

var game_root: Node3D
var player: CharacterBody3D
var host: CharacterBody3D
var panel: PanelContainer
var open_button: Button
var items_esp := false
var enemy_esp := false
var noclip_enabled := false
var fly_enabled := false
var god_enabled := false

func setup(root: Node3D, player_ref: CharacterBody3D, host_ref: CharacterBody3D) -> void:
	game_root = root
	player = player_ref
	host = host_ref
	_build_panel()

func _ready() -> void:
	set_process_unhandled_input(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		if panel:
			panel.visible = not panel.visible
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if panel.visible else Input.MOUSE_MODE_CAPTURED

func _build_panel() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)

	open_button = Button.new()
	open_button.text = "DEV"
	open_button.position = Vector2(-104, 22)
	open_button.size = Vector2(82, 44)
	open_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	layer.add_child(open_button)
	open_button.pressed.connect(func():
		panel.visible = not panel.visible
	)

	panel = PanelContainer.new()
	panel.position = Vector2(24, 72)
	panel.size = Vector2(310, 520)
	panel.visible = false
	layer.add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.065, 0.96)
	style.border_color = Color(0.15, 0.82, 0.72)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)

	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	panel.add_child(list)

	var title := Label.new()
	title.text = "THELAST  /  DEV PANEL"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.28, 1.0, 0.82))
	list.add_child(title)

	var hint := Label.new()
	hint.text = "LOCAL TEST BUILD  •  F1 TO CLOSE"
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", Color(0.55, 0.65, 0.7))
	list.add_child(hint)

	_add_toggle(list, "ESP — ITEMS", func(v): _set_items_esp(v))
	_add_toggle(list, "ESP — THE HOST", func(v): _set_enemy_esp(v))
	_add_toggle(list, "NOCLIP", func(v): _set_noclip(v))
	_add_toggle(list, "FLY MODE", func(v): _set_fly(v))
	_add_toggle(list, "GOD MODE", func(v): god_enabled = v; player.god_mode = v)
	_add_button(list, "TELEPORT TO EXIT", _teleport_exit)
	_add_button(list, "TELEPORT TO HOST", _teleport_host)
	_add_button(list, "RESTART LEVEL", func(): game_root.restart_level())

	var close_btn := Button.new()
	close_btn.text = "CLOSE PANEL"
	close_btn.pressed.connect(func():
		panel.visible = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	)
	list.add_child(close_btn)

func _add_toggle(parent: VBoxContainer, label_text: String, callback: Callable) -> void:
	var check := CheckButton.new()
	check.text = label_text
	check.add_theme_color_override("font_color", Color(0.88, 0.93, 0.95))
	check.toggled.connect(callback)
	parent.add_child(check)

func _add_button(parent: VBoxContainer, label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size.y = 38
	button.pressed.connect(callback)
	parent.add_child(button)

func _set_items_esp(value: bool) -> void:
	items_esp = value
	for item in get_tree().get_nodes_in_group("collectible_items"):
		if item.has_method("set_esp_enabled"):
			item.set_esp_enabled(value)
	# Fallback: discover current item nodes even before group registration is added.
	for node in game_root.get_children():
		if node.has_method("set_esp_enabled") and node != host:
			node.set_esp_enabled(value)

func _set_enemy_esp(value: bool) -> void:
	enemy_esp = value
	if is_instance_valid(host):
		host.set_esp_enabled(value)

func _set_noclip(value: bool) -> void:
	noclip_enabled = value
	player.set_noclip(value)

func _set_fly(value: bool) -> void:
	fly_enabled = value
	player.fly_mode = value

func _teleport_exit() -> void:
	player.teleport_to(Vector3(0, 0.2, 9.2))

func _teleport_host() -> void:
	if is_instance_valid(host):
		player.teleport_to(host.global_position + Vector3(0, 0, 1.8))
