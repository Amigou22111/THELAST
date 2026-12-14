extends CharacterBody3D

@export var patrol_speed := 1.35
@export var chase_speed := 2.65
@export var detection_distance := 9.0
var target: Node3D
var chasing := false
var patrol_origin := Vector3.ZERO
var patrol_phase := 0.0
var esp_label: Label3D

func _ready() -> void:
	patrol_origin = global_position
	var body_mesh := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.42
	capsule_mesh.height = 1.85
	body_mesh.mesh = capsule_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.105, 0.105)
	mat.roughness = 0.95
	body_mesh.material_override = mat
	body_mesh.position.y = 0.95
	add_child(body_mesh)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	esp_label = Label3D.new()
	esp_label.text = "THE HOST"
	esp_label.position.y = 2.25
	esp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	esp_label.font_size = 36
	esp_label.modulate = Color(1.0, 0.28, 0.22)
	esp_label.visible = false
	add_child(esp_label)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var distance := global_position.distance_to(target.global_position)
	chasing = distance < detection_distance
	var move_dir := Vector3.ZERO
	if chasing:
		move_dir = (target.global_position - global_position).normalized()
	else:
		patrol_phase += delta * 0.45
		var patrol_target := patrol_origin + Vector3(sin(patrol_phase) * 3.0, 0, cos(patrol_phase * 0.7) * 2.0)
		move_dir = (patrol_target - global_position).normalized()

	var speed := chase_speed if chasing else patrol_speed
	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	move_and_slide()
	if move_dir.length() > 0.05:
		look_at(global_position + Vector3(move_dir.x, 0, move_dir.z), Vector3.UP)

	if distance < 1.15 and not target.god_mode:
		# Prototype fail state: return player to the starting area.
		target.teleport_to(Vector3(0, 0.15, 9))

func set_esp_enabled(value: bool) -> void:
	esp_label.visible = value
