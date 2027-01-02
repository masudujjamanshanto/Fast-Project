extends Node3D

@export var lane_z := 0.0
@export var start_x := -125.0
@export var end_x := 125.0
@export var cruise_speed := 7.0
@export var direction := 1.0
@export var body_color := Color(0.82, 0.72, 0.22)
@export var auto_rickshaw := false

func _ready() -> void:
    position = Vector3(start_x, 0.0, lane_z)
    # Vehicle meshes face +X; reverse the body for lanes travelling toward -X.
    rotation.y = 0.0 if direction > 0.0 else PI
    _build_vehicle()
    _add_impact_area()

func _process(delta: float) -> void:
    position.x += cruise_speed * direction * delta
    if direction > 0.0 and position.x > end_x:
        position.x = start_x
    elif direction < 0.0 and position.x < end_x:
        position.x = start_x

func _add_impact_area() -> void:
    var impact_area := Area3D.new()
    impact_area.name = "TrafficImpactArea"
    impact_area.collision_layer = 4
    impact_area.collision_mask = 0
    impact_area.monitoring = false
    impact_area.monitorable = true
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(3.0 if not auto_rickshaw else 2.0, 1.8, 1.7)
    collision.shape = shape
    collision.position.y = 0.9
    impact_area.add_child(collision)
    add_child(impact_area)

func _build_vehicle() -> void:
    var chassis_size := Vector3(2.8, 0.72, 1.45) if not auto_rickshaw else Vector3(1.8, 0.85, 1.25)
    _add_box("Body", Vector3(0, 0.72, 0), chassis_size, body_color)
    if not auto_rickshaw:
        _add_box("Cabin", Vector3(-0.12, 1.28, 0), Vector3(1.45, 0.72, 1.25), Color(0.12, 0.22, 0.29))
        _add_box("Roof", Vector3(-0.12, 1.67, 0), Vector3(1.55, 0.12, 1.32), body_color.lightened(0.12))
    else:
        _add_box("Canopy", Vector3(-0.12, 1.42, 0), Vector3(1.25, 0.12, 1.35), Color(0.10, 0.48, 0.34))
        _add_box("PassengerBay", Vector3(-0.12, 1.08, 0), Vector3(1.2, 0.48, 1.15), Color(0.12, 0.24, 0.22))
    for x in [-0.88, 0.88]:
        for z in [-0.76, 0.76]:
            if auto_rickshaw and x > 0.0:
                continue
            var wheel := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.28 if not auto_rickshaw else 0.22
            cylinder.bottom_radius = cylinder.top_radius
            cylinder.height = 0.18
            wheel.mesh = cylinder
            wheel.position = Vector3(x, 0.34, z)
            wheel.rotation.x = PI / 2.0
            var rubber := StandardMaterial3D.new()
            rubber.albedo_color = Color(0.035, 0.04, 0.045)
            wheel.material_override = rubber
            add_child(wheel)
    var front := 1.42 if not auto_rickshaw else 0.92
    for z in [-0.42, 0.42]:
        _add_box("Headlight", Vector3(front, 0.82, z), Vector3(0.08, 0.18, 0.22), Color(1.0, 0.88, 0.58))

func _add_box(label: String, local_position: Vector3, dimensions: Vector3, tint: Color) -> void:
    var mesh := MeshInstance3D.new()
    mesh.name = label
    var shape := BoxMesh.new()
    shape.size = dimensions
    mesh.mesh = shape
    mesh.position = local_position
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.72
    mesh.material_override = material
    add_child(mesh)
