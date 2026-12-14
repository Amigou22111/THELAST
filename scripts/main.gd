extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HOST_SCRIPT = preload("res://scripts/host.gd")
const ITEM_SCRIPT = preload("res://scripts/item.gd")
const ADMIN_SCRIPT = preload("res://scripts/admin_panel.gd")

var player: CharacterBody3D
var host: CharacterBody3D
var exit_area: Area3D
var status_label: Label
var collected_key := false
var admin_panel: Control

func _ready() -> void:
	_build_world()
	_spawn_player()
	_spawn_host()
	_spawn_items()
	_build_exit()
	_build_hud()
	admin_panel = ADMIN_SCRIPT.new()
	add_child(admin_panel)
	admin_panel.setup(self, player, host)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.18, 0.19, 0.23)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 0.35
	sun.shadow_enabled = true
	add_child(sun)

	_box("Ground", Vector3(0, -0.25, 0), Vector3(24, 0.5, 24), Color(0.12, 0.105, 0.09))
	# Outer walls and internal partitions form a compact first-floor test layout.
	_box("North wall", Vector3(0, 2, -12), Vector3(24, 4, 0.4), Color(0.19, 0.16, 0.14))
	_box("South wall", Vector3(0, 2, 12), Vector3(24, 4, 0.4), Color(0.19, 0.16, 0.14))
	_box("West wall", Vector3(-12, 2, 0), Vector3(0.4, 4, 24), Color(0.19, 0.16, 0.14))
	_box("East wall", Vector3(12, 2, 0), Vector3(0.4, 4, 24), Color(0.19, 0.16, 0.14))
	_box("Hall partition A", Vector3(-4, 1.5, -4), Vector3(0.25, 3, 8), Color(0.16, 0.14, 0.13))
	_box("Hall partition B", Vector3(4, 1.5, 3), Vector3(0.25, 3, 10), Color(0.16, 0.14, 0.13))
	_box("Room divider", Vector3(0, 1.5, 5), Vector3(8, 3, 0.25), Color(0.16, 0.14, 0.13))
	_box("Ceiling", Vector3(0, 4.2, 0), Vector3(24, 0.4, 24), Color(0.11, 0.10, 0.095))

	for p in [Vector3(-8, 2.4, -8), Vector3(8, 2.4, -8), Vector3(-8, 2.4, 8), Vector3(8, 2.4, 8)]:
		var lamp := OmniLight3D.new()
		lamp.position = p
		lamp.light_color = Color(1.0, 0.72, 0.48)
		lamp.light_energy = 0.7
		lamp.omni_range = 7.0
		add_child(lamp)

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var shape_mesh := BoxMesh.new()
	shape_mesh.size = size
	mesh.mesh = shape_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	mesh.material_override = mat
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.15, 9)
	add_child(player)

func _spawn_host() -> void:
	host = CharacterBody3D.new()
	host.name = "THE_HOST"
	host.set_script(HOST_SCRIPT)
	host.position = Vector3(0, 0.1, -7)
	add_child(host)
	host.set_meta("target", player)

func _spawn_items() -> void:
	_make_item("Front Door Key", Vector3(-8, 0.35, 7), "key")
	_make_item("Flashlight", Vector3(7, 0.35, 7), "flashlight")
	_make_item("Old Hammer", Vector3(-8, 0.35, -7), "tool")

func _make_item(item_name: String, pos: Vector3, kind: String) -> void:
	var item := Area3D.new()
	item.name = item_name.replace(" ", "_")
	item.set_script(ITEM_SCRIPT)
	item.position = pos
	item.set_meta("item_name", item_name)
	item.set_meta("item_kind", kind)
	add_child(item)

func _build_exit() -> void:
	exit_area = Area3D.new()
	exit_area.name = "FrontExit"
	exit_area.position = Vector3(0, 1, 11.1)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3.0, 2.5, 0.25)
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.12, 0.11)
	mat.emission_enabled = true
	mat.emission = Color(0.05, 0.35, 0.22)
	mat.emission_energy_multiplier = 0.6
	mesh.material_override = mat
	exit_area.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3, 2.5, 1.0)
	collision.shape = shape
	exit_area.add_child(collision)
	exit_area.body_entered.connect(_on_exit_body_entered)
	add_child(exit_area)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(22, 18)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.86))
	status_label.text = "THE LAST GUEST  |  Find the front door key"
	layer.add_child(status_label)

func on_item_collected(item_kind: String, item_name: String) -> void:
	if item_kind == "key":
		collected_key = true
		status_label.text = "KEY FOUND — reach the front exit"
	elif item_kind == "flashlight":
		player.set_flashlight_available(true)
	else:
		status_label.text = item_name + " collected"

func _on_exit_body_entered(body: Node3D) -> void:
	if body == player:
		if collected_key:
			status_label.text = "ESCAPED — Prototype 1 complete"
			player.set_physics_process(false)
			host.set_physics_process(false)
		else:
			status_label.text = "The exit is locked. Find the key."

func restart_level() -> void:
	get_tree().reload_current_scene()
