extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HOST_SCRIPT = preload("res://scripts/host.gd")
const ITEM_SCRIPT = preload("res://scripts/item.gd")
const ADMIN_SCRIPT = preload("res://scripts/admin_panel.gd")

var player: CharacterBody3D
var host: CharacterBody3D
var status_label: Label
var objective_label: Label
var collected_key := false
var collected_items: Array[String] = []
var escaped := false
var exit_door: Node3D

func _ready() -> void:
	_build_world()
	_spawn_player()
	_spawn_host()
	_spawn_items()
	_build_exit()
	_build_hud()
	var admin := ADMIN_SCRIPT.new()
	add_child(admin)
	admin.call("setup", self, player, host)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.018, 0.021, 0.028)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34, 0.31, 0.29)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 0.22
	sun.shadow_enabled = true
	add_child(sun)

	_box("Ground", Vector3(0, -0.25, 0), Vector3(24, 0.5, 24), Color(0.12, 0.105, 0.09))
	_box("North wall", Vector3(0, 2, -12), Vector3(24, 4, 0.4), Color(0.19, 0.16, 0.14))
	_box("South wall left", Vector3(-7.5, 2, 12), Vector3(9, 4, 0.4), Color(0.19, 0.16, 0.14))
	_box("South wall right", Vector3(7.5, 2, 12), Vector3(9, 4, 0.4), Color(0.19, 0.16, 0.14))
	_box("West wall", Vector3(-12, 2, 0), Vector3(0.4, 4, 24), Color(0.19, 0.16, 0.14))
	_box("East wall", Vector3(12, 2, 0), Vector3(0.4, 4, 24), Color(0.19, 0.16, 0.14))
	_box("Ceiling", Vector3(0, 4.2, 0), Vector3(24, 0.4, 24), Color(0.11, 0.10, 0.095))

	# Furniture is placed near the perimeter so the enemy can navigate the test floor.
	_box("Dining table", Vector3(-7.2, 0.65, -1.5), Vector3(2.4, 0.18, 1.4), Color(0.20, 0.12, 0.075), false)
	_box("Side cabinet", Vector3(8.7, 0.9, -7.5), Vector3(1.0, 1.8, 2.2), Color(0.16, 0.105, 0.07), false)
	_box("Sofa", Vector3(7.5, 0.45, 2.0), Vector3(2.8, 0.9, 1.2), Color(0.12, 0.13, 0.14), false)

	for p in [Vector3(-8, 2.4, -8), Vector3(8, 2.4, -8), Vector3(-8, 2.4, 8), Vector3(8, 2.4, 8)]:
		var lamp := OmniLight3D.new()
		lamp.position = p
		lamp.light_color = Color(1.0, 0.72, 0.48)
		lamp.light_energy = 0.62
		lamp.omni_range = 7.0
		add_child(lamp)

func _box(label: String, pos: Vector3, size: Vector3, color: Color, solid := true) -> StaticBody3D:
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
	if solid:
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
	player.position = Vector3(0, 0.05, 9)
	add_child(player)

func _spawn_host() -> void:
	host = CharacterBody3D.new()
	host.name = "THE_HOST"
	host.set_script(HOST_SCRIPT)
	host.position = Vector3(0, 0.05, -7)
	add_child(host)
	host.set("target", player)

func _spawn_items() -> void:
	_make_item("Front Door Key", Vector3(-8, 0.25, 7), "key")
	_make_item("Flashlight", Vector3(8, 0.25, 7), "flashlight")
	_make_item("Noisemaker", Vector3(-8, 0.25, -7), "noise")

func _make_item(item_name: String, pos: Vector3, kind: String) -> void:
	var item := Area3D.new()
	item.name = item_name.replace(" ", "_")
	item.set_script(ITEM_SCRIPT)
	item.position = pos
	item.set_meta("item_name", item_name)
	item.set_meta("item_kind", kind)
	add_child(item)

func spawn_debug_item(pos: Vector3) -> void:
	_make_item("Debug Pickup", pos, "debug")

func _build_exit() -> void:
	exit_door = Node3D.new()
	exit_door.name = "ExitDoorVisual"
	exit_door.position = Vector3(0, 0.0, 11.72)
	var door_mesh := MeshInstance3D.new()
	var door_box := BoxMesh.new()
	door_box.size = Vector3(2.8, 3.2, 0.18)
	door_mesh.mesh = door_box
	var door_mat := StandardMaterial3D.new()
	door_mat.albedo_color = Color(0.10, 0.075, 0.055)
	door_mat.roughness = 0.78
	door_mesh.material_override = door_mat
	door_mesh.position = Vector3(0, 1.6, 0)
	exit_door.add_child(door_mesh)
	add_child(exit_door)

	var exit_area := Area3D.new()
	exit_area.name = "FrontExit"
	exit_area.position = Vector3(0, 1, 11.45)
	exit_area.collision_layer = 0
	exit_area.collision_mask = 1
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3.0, 2.5, 0.16)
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
	shape.size = Vector3(3.0, 2.5, 1.4)
	collision.shape = shape
	exit_area.add_child(collision)
	exit_area.body_entered.connect(_on_exit_body_entered)
	add_child(exit_area)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(360, 76)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 3)
	panel.add_child(stack)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.text = "THE LAST GUEST  •  Find the front door key"
	stack.add_child(status_label)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 13)
	objective_label.add_theme_color_override("font_color", Color(0.65, 0.78, 0.75))
	objective_label.text = "OBJECTIVE: Search the house"
	stack.add_child(objective_label)

func on_item_collected(item_kind: String, item_name: String) -> void:
	if collected_items.has(item_kind):
		status_label.text = "Already collected: " + item_name
		return
	collected_items.append(item_kind)
	if item_kind == "key":
		collected_key = true
		status_label.text = "FRONT DOOR KEY FOUND"
		objective_label.text = "OBJECTIVE: Reach the front exit"
	elif item_kind == "flashlight":
		player.set("flashlight_available", true)
		player.call("toggle_flashlight")
		status_label.text = "FLASHLIGHT COLLECTED"
	else:
		if item_kind == "noise":
			player.call("set_noise_maker_available", true)
		status_label.text = item_name.to_upper() + " COLLECTED"
	_update_objective()

func _update_objective() -> void:
	if not collected_key:
		objective_label.text = "OBJECTIVE: Find the front door key"
	else:
		objective_label.text = "OBJECTIVE: Escape through the front door"

func _on_exit_body_entered(body: Node3D) -> void:
	if body != player or escaped:
		return
	if collected_key:
		escaped = true
		if is_instance_valid(exit_door):
			var door_tween := create_tween()
			door_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			door_tween.tween_property(exit_door, "rotation:y", deg_to_rad(-92.0), 1.1)
		var hud_tween := create_tween()
		hud_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		status_label.modulate.a = 0.0
		objective_label.modulate.a = 0.0
		hud_tween.tween_property(status_label, "modulate:a", 1.0, 0.65)
		hud_tween.parallel().tween_property(objective_label, "modulate:a", 1.0, 0.65)
		status_label.text = "YOU ESCAPED"
		objective_label.text = "PROTOTYPE 1 COMPLETE"
		player.set_physics_process(false)
		host.set_physics_process(false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		status_label.text = "THE EXIT IS LOCKED"
		objective_label.text = "OBJECTIVE: Find the front door key"

func player_caught() -> void:
	if escaped:
		return
	status_label.text = "THE HOST CAUGHT YOU"
	objective_label.text = "Returning to the entrance..."
	player.call("teleport_to", Vector3(0, 0.05, 9))
	if is_instance_valid(host):
		host.global_position = Vector3(0, 0.05, -7)

func restart_level() -> void:
	get_tree().reload_current_scene()
