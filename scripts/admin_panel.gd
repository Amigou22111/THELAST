extends Control

var game_root: Node3D
var player: CharacterBody3D
var host: CharacterBody3D
var panel: PanelContainer
var items_esp := false
var enemy_esp := false

func setup(root: Node3D, player_ref: CharacterBody3D, host_ref: CharacterBody3D) -> void:
	game_root = root
	player = player_ref
	host = host_ref
	_build_panel()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		_toggle_panel()

func _toggle_panel() -> void:
	if not panel:
		return
	panel.visible = not panel.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if panel.visible else Input.MOUSE_MODE_CAPTURED

func _build_panel() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)

	var open_button := Button.new()
	open_button.text = "DEV"
	open_button.size = Vector2(82, 44)
	open_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	open_button.position = Vector2(-100, 18)
	open_button.focus_mode = Control.FOCUS_NONE
	layer.add_child(open_button)
	open_button.pressed.connect(_toggle_panel)

	panel = PanelContainer.new()
	panel.position = Vector2(18, 72)
	panel.size = Vector2(310, 490)
	panel.visible = false
	layer.add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.065, 0.97)
	style.border_color = Color(0.15, 0.82, 0.72)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 7)
	scroll.add_child(list)

	var title := Label.new()
	title.text = "THELAST  /  DEV PANEL"
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(0.28, 1.0, 0.82))
	list.add_child(title)

	var hint := Label.new()
	hint.text = "LOCAL TEST BUILD  •  F1 TO CLOSE"
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", Color(0.55, 0.65, 0.7))
	list.add_child(hint)

	_add_toggle(list, "ESP — ALL ITEMS", _set_items_esp)
	_add_toggle(list, "ESP — KEYS ONLY", _set_keys_esp)
	_add_toggle(list, "ESP — THE HOST", _set_enemy_esp)
	_add_toggle(list, "NOCLIP", _set_noclip)
	_add_toggle(list, "FLY MODE", _set_fly)
	_add_toggle(list, "GOD MODE", _set_god)
	_add_toggle(list, "FREEZE THE HOST", _set_enemy_frozen)
	_add_button(list, "SPEED x1", func(): _set_speed(1.0))
	_add_button(list, "SPEED x1.5", func(): _set_speed(1.5))
	_add_button(list, "SPEED x2.5", func(): _set_speed(2.5))
	_add_button(list, "SPAWN TEST PICKUP", _spawn_test_item)
	_add_button(list, "TELEPORT TO EXIT", _teleport_exit)
	_add_button(list, "TELEPORT TO THE HOST", _teleport_host)
	_add_button(list, "RESTART LEVEL", _restart)

	var close_btn := Button.new()
	close_btn.text = "CLOSE PANEL"
	close_btn.pressed.connect(_toggle_panel)
	list.add_child(close_btn)

func _add_toggle(parent: VBoxContainer, label_text: String, callback: Callable) -> void:
	var check := CheckButton.new()
	check.text = label_text
	check.add_theme_color_override("font_color", Color(0.88, 0.93, 0.95))
	check.focus_mode = Control.FOCUS_NONE
	check.toggled.connect(callback)
	parent.add_child(check)

func _add_button(parent: VBoxContainer, label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size.y = 38
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(callback)
	parent.add_child(button)

func _set_items_esp(value: bool) -> void:
	items_esp = value
	for item in get_tree().get_nodes_in_group("collectible_items"):
		if item.has_method("set_esp_enabled"):
			item.call("set_esp_enabled", value)

func _set_keys_esp(value: bool) -> void:
	for item in get_tree().get_nodes_in_group("collectible_items"):
		if item.has_method("set_key_esp_enabled"):
			item.call("set_key_esp_enabled", value)

func _set_enemy_esp(value: bool) -> void:
	enemy_esp = value
	if is_instance_valid(host):
		host.call("set_esp_enabled", value)

func _set_enemy_frozen(value: bool) -> void:
	if is_instance_valid(host):
		host.call("set_ai_enabled", not value)

func _set_speed(value: float) -> void:
	player.call("set_speed_multiplier", value)

func _spawn_test_item() -> void:
	var spawn_position: Vector3 = player.global_position + -player.global_transform.basis.z * 2.0
	game_root.call("spawn_debug_item", spawn_position)

func _set_noclip(value: bool) -> void:
	player.call("set_noclip", value)

func _set_fly(value: bool) -> void:
	player.call("set_fly_mode", value)

func _set_god(value: bool) -> void:
	player.call("set_god_mode", value)

func _teleport_exit() -> void:
	player.call("teleport_to", Vector3(0, 0.05, 10.9))

func _teleport_host() -> void:
	if is_instance_valid(host):
		player.call("teleport_to", host.global_position + Vector3(0, 0.0, 1.8))

func _restart() -> void:
	game_root.call("restart_level")
