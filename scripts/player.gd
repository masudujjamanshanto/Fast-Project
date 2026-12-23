extends CharacterBody3D

@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var jump_velocity := 4.4
@export var look_sensitivity := 0.004

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var yaw := 0.0
var pitch := -0.12
var move_input := Vector2.ZERO
var sprinting := false
var jump_requested := false
var camera_pivot: Node3D

func _ready() -> void:
    _add_visual()
    _add_collision()
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.45, 0)
    add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.0, 5.4)
    camera.rotation.x = pitch
    camera.current = true
    camera_pivot.add_child(camera)

func set_move_input(value: Vector2) -> void:
    move_input = value.limit_length(1.0)

func set_sprinting(value: bool) -> void:
    sprinting = value

func request_jump() -> void:
    jump_requested = true

func look_by(delta_pixels: Vector2) -> void:
    yaw -= delta_pixels.x * look_sensitivity
    pitch = clamp(pitch - delta_pixels.y * look_sensitivity, -0.75, 0.28)
    rotation.y = yaw
    camera_pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    if jump_requested and is_on_floor():
        velocity.y = jump_velocity
    jump_requested = false

    var direction := (transform.basis * Vector3(move_input.x, 0, move_input.y)).normalized()
    var speed := sprint_speed if sprinting else walk_speed
    if direction.length() > 0.01:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * 8.0 * delta)
    move_and_slide()

func _add_visual() -> void:
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.34
    capsule.height = 1.75
    mesh.mesh = capsule
    mesh.position.y = 0.88
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.10, 0.28, 0.72)
    material.roughness = 0.72
    mesh.material_override = material
    add_child(mesh)

func _add_collision() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.75
    collision.shape = capsule
    collision.position.y = 0.88
    add_child(collision)
