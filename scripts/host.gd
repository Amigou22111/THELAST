extends CharacterBody3D

@export var patrol_speed := 1.25
@export var chase_speed := 2.45
@export var detection_distance := 10.0
var target: Node3D
var chasing := false
var patrol_origin := Vector3.ZERO
var patrol_phase := 0.0
var esp_label: Label3D
var visual_body: MeshInstance3D
var anim_time := 0.0
var caught_cooldown := 0.0
var investigate_timer := 0.0
var investigate_position := Vector3.ZERO
var ai_enabled := true

func _ready() -> void:
	patrol_origin = global_position
	visual_body = MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.42
	capsule_mesh.height = 1.85
	visual_body.mesh = capsule_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.105, 0.105)
	mat.roughness = 0.95
	visual_body.material_override = mat
	visual_body.position.y = 0.95
	add_child(visual_body)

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
	esp_label.no_depth_test = true
	esp_label.font_size = 36
	esp_label.modulate = Color(1.0, 0.28, 0.22)
	esp_label.visible = false
	add_child(esp_label)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	if not ai_enabled:
		velocity = Vector3.ZERO
		return
	anim_time += delta
	caught_cooldown = maxf(0.0, caught_cooldown - delta)
	investigate_timer = maxf(0.0, investigate_timer - delta)
	var distance := global_position.distance_to(target.global_position)
	chasing = distance < detection_distance
	var move_dir := Vector3.ZERO
	if investigate_timer > 0.0:
		move_dir = investigate_position - global_position
		move_dir.y = 0.0
		move_dir = move_dir.normalized()
	elif chasing:
		move_dir = target.global_position - global_position
		move_dir.y = 0.0
		move_dir = move_dir.normalized()
	else:
		patrol_phase += delta * 0.35
		var patrol_target := patrol_origin + Vector3(sin(patrol_phase) * 2.4, 0.0, cos(patrol_phase * 0.7) * 1.8)
		move_dir = (patrol_target - global_position).normalized()

	velocity.x = move_dir.x * (chase_speed if chasing else patrol_speed)
	velocity.z = move_dir.z * (chase_speed if chasing else patrol_speed)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	var moving := Vector2(velocity.x, velocity.z).length() > 0.12
	if is_instance_valid(visual_body):
		visual_body.position.y = 0.95 + (sin(anim_time * (10.0 if chasing else 6.5)) * 0.055 if moving else 0.0)
		visual_body.rotation.z = (sin(anim_time * 5.0) * 0.035 if moving else 0.0)
	if move_dir.length() > 0.05:
		look_at(global_position + Vector3(move_dir.x, 0.0, move_dir.z), Vector3.UP)

	if distance < 1.2 and caught_cooldown <= 0.0 and not bool(target.get("god_mode")):
		caught_cooldown = 2.5
		var game := get_tree().current_scene
		if game and game.has_method("player_caught"):
			game.call("player_caught")

func set_ai_enabled(value: bool) -> void:
	ai_enabled = value
	if not value:
		velocity = Vector3.ZERO

func investigate_noise(position: Vector3, seconds: float) -> void:
	investigate_position = position
	investigate_timer = maxf(investigate_timer, seconds)
	chasing = false

func set_esp_enabled(value: bool) -> void:
	esp_label.visible = value
