extends Node3D

@export var walk_speed := 1.15
@export var patrol_radius := 5.0
@export var shirt_color := Color(0.22, 0.42, 0.68)

var _origin := Vector3.ZERO
var _target := Vector3.ZERO
var _rng := RandomNumberGenerator.new()
var _wait_time := 0.0

func _ready() -> void:
    _origin = position
    _rng.randomize()
    _choose_target()
    _build_visual()

func _process(delta: float) -> void:
    if _wait_time > 0.0:
        _wait_time -= delta
        return
    var flat_target := Vector3(_target.x, position.y, _target.z)
    var offset := flat_target - position
    if offset.length() < 0.35:
        _wait_time = _rng.randf_range(0.4, 2.0)
        _choose_target()
        return
    var direction := offset.normalized()
    position += direction * walk_speed * delta
    if direction.length_squared() > 0.01:
        look_at(position + direction, Vector3.UP)

func _choose_target() -> void:
    var angle := _rng.randf_range(0.0, TAU)
    var radius := _rng.randf_range(1.0, patrol_radius)
    _target = _origin + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)

func _build_visual() -> void:
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.27
    capsule.height = 1.55
    body.mesh = capsule
    body.position.y = 0.78
    var material := StandardMaterial3D.new()
    material.albedo_color = shirt_color
    material.roughness = 0.88
    body.material_override = material
    add_child(body)

    var head := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.19
    sphere.height = 0.38
    head.mesh = sphere
    head.position = Vector3(0.0, 1.67, 0.0)
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.63, 0.43, 0.31)
    head.material_override = skin
    add_child(head)
