extends CharacterBody3D

@export var acceleration := 18.0
@export var max_speed := 22.0
@export var steering_rate := 1.65
@export var brake_rate := 24.0

var _throttle := 0.0
var _steering := 0.0
var _speed := 0.0
var _handbrake := false
var _driver: Node3D
var _camera: Camera3D
var _condition := 100.0
var _damage_cooldown := 0.0
var _condition_label: Label3D

func _ready() -> void:
    add_to_group("drivable_vehicle")
    _build_vehicle()
    _build_traffic_sensor()
    _camera = Camera3D.new()
    _camera.name = "VehicleCamera"
    _camera.position = Vector3(0.0, 4.0, 7.0)
    _camera.rotation_degrees.x = -18.0
    _camera.current = false
    add_child(_camera)

func set_drive_input(value: Vector2) -> void:
    _steering = clampf(value.x, -1.0, 1.0)
    _throttle = clampf(-value.y, -1.0, 1.0)

func set_handbrake(active: bool) -> void:
    _handbrake = active

func enter_vehicle(driver: Node3D) -> void:
    _driver = driver
    _camera.current = true

func exit_vehicle() -> void:
    if is_instance_valid(_driver):
        _driver.global_position = global_position + global_transform.basis.x * 2.8 + Vector3.UP * 0.2
        _driver.set_driving_vehicle(null)
        _driver.visible = true
        _driver.set_physics_process(true)
    _driver = null
    _handbrake = false
    _camera.current = false

func _physics_process(delta: float) -> void:
    _damage_cooldown = maxf(0.0, _damage_cooldown - delta)
    if _driver == null:
        return
    var safe_max_speed := lerpf(8.0, max_speed, _condition / 100.0)
    if _handbrake:
        _speed = move_toward(_speed, 0.0, brake_rate * 3.2 * delta)
    elif absf(_throttle) > 0.05:
        _speed = move_toward(_speed, _throttle * safe_max_speed, acceleration * delta)
    else:
        _speed = move_toward(_speed, 0.0, brake_rate * delta)
    if absf(_speed) > 0.25:
        var reverse_sign := 1.0 if _speed >= 0.0 else -1.0
        var steering_scale := 0.45 if _handbrake else 1.0
        rotate_y(-_steering * steering_rate * delta * reverse_sign * steering_scale * clampf(absf(_speed) / 5.0, 0.2, 1.0))
    velocity = -global_transform.basis.z * _speed
    move_and_slide()

func _build_traffic_sensor() -> void:
    var sensor := Area3D.new()
    sensor.name = "TrafficImpactSensor"
    sensor.collision_layer = 2
    sensor.collision_mask = 4
    sensor.monitoring = true
    sensor.monitorable = false
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(3.4, 1.9, 4.0)
    collision.shape = shape
    collision.position.y = 0.85
    sensor.add_child(collision)
    sensor.area_entered.connect(_on_traffic_area_entered)
    add_child(sensor)

func _on_traffic_area_entered(_area: Area3D) -> void:
    if _damage_cooldown > 0.0:
        return
    _damage_cooldown = 0.9
    _condition = maxf(0.0, _condition - 18.0)
    _condition_label.text = "CAR CONDITION: %d%%" % int(round(_condition))
    if _condition <= 0.0:
        _speed = move_toward(_speed, 0.0, 8.0)
    else:
        _speed *= 0.55

func _build_vehicle() -> void:
    _add_box("Chassis", Vector3(0, 0.72, 0), Vector3(3.0, 0.72, 1.55), Color(0.12, 0.38, 0.68))
    _add_box("Cabin", Vector3(0, 1.28, 0), Vector3(1.65, 0.72, 1.35), Color(0.10, 0.18, 0.24))
    _add_box("Roof", Vector3(0, 1.67, 0), Vector3(1.72, 0.12, 1.4), Color(0.16, 0.46, 0.76))
    for x in [-1.0, 1.0]:
        for z in [-0.82, 0.82]:
            var wheel := MeshInstance3D.new()
            var mesh := CylinderMesh.new()
            mesh.top_radius = 0.32
            mesh.bottom_radius = 0.32
            mesh.height = 0.2
            wheel.mesh = mesh
            wheel.position = Vector3(x, 0.35, z)
            wheel.rotation.x = PI / 2.0
            var material := StandardMaterial3D.new()
            material.albedo_color = Color(0.025, 0.03, 0.035)
            wheel.material_override = material
            add_child(wheel)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(3.0, 1.7, 1.6)
    collision.shape = shape
    collision.position.y = 0.85
    add_child(collision)

    _condition_label = Label3D.new()
    _condition_label.name = "VehicleCondition"
    _condition_label.text = "CAR CONDITION: 100%"
    _condition_label.position = Vector3(0.0, 2.25, 0.0)
    _condition_label.font_size = 32
    _condition_label.pixel_size = 0.006
    _condition_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(_condition_label)

func _add_box(label: String, local_position: Vector3, dimensions: Vector3, tint: Color) -> void:
    var mesh := MeshInstance3D.new()
    mesh.name = label
    var box := BoxMesh.new()
    box.size = dimensions
    mesh.mesh = box
    mesh.position = local_position
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.68
    mesh.material_override = material
    add_child(mesh)
