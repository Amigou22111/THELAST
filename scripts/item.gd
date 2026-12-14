extends Area3D

var item_name := "Unknown item"
var item_kind := "tool"
var esp_label: Label3D
var esp_all := false
var esp_keys := false

func _ready() -> void:
	add_to_group("collectible_items")
	item_name = str(get_meta("item_name", "Unknown item"))
	item_kind = str(get_meta("item_kind", "tool"))
	collision_layer = 2
	collision_mask = 0
	monitoring = true
	monitorable = true

	var visual := Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	var mesh := MeshInstance3D.new()
	var shape_mesh := BoxMesh.new()
	shape_mesh.size = Vector3(0.42, 0.16, 0.22)
	mesh.mesh = shape_mesh
	var mat := StandardMaterial3D.new()
	if item_kind == "key":
		mat.albedo_color = Color(0.9, 0.68, 0.18)
	elif item_kind == "flashlight":
		mat.albedo_color = Color(0.18, 0.22, 0.25)
	else:
		mat.albedo_color = Color(0.42, 0.25, 0.14)
	mat.metallic = 0.55
	mesh.material_override = mat
	visual.add_child(mesh)
	var spin := create_tween().set_loops()
	spin.tween_property(visual, "rotation:y", TAU, 4.0).from(0.0)
	var bob := create_tween().set_loops()
	bob.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(visual, "position:y", 0.18, 1.0).from(0.0)
	bob.tween_property(visual, "position:y", 0.0, 1.0)

	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 2.0, 0.9)
	collision.shape = box
	collision.position.y = 0.55
	add_child(collision)

	esp_label = Label3D.new()
	esp_label.text = item_name
	esp_label.position.y = 0.8
	esp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	esp_label.no_depth_test = true
	esp_label.font_size = 32
	esp_label.modulate = Color(0.35, 1.0, 0.7)
	esp_label.visible = false
	add_child(esp_label)

func set_esp_enabled(value: bool) -> void:
	esp_all = value
	_update_esp()

func set_key_esp_enabled(value: bool) -> void:
	esp_keys = value
	_update_esp()

func _update_esp() -> void:
	esp_label.visible = esp_all or (esp_keys and item_kind == "key")

func collect(_collector: Node) -> void:
	if not is_inside_tree():
		return
	var game := get_tree().current_scene
	if game and game.has_method("on_item_collected"):
		game.call("on_item_collected", item_kind, item_name)
	queue_free()
