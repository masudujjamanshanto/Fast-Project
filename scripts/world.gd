extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_vehicle.gd")
const PEDESTRIAN_SCRIPT = preload("res://scripts/pedestrian.gd")
const DRIVABLE_VEHICLE_SCRIPT = preload("res://scripts/drivable_vehicle.gd")

var _autosave_timer := 0.0
var _mission_completed := false

func _ready() -> void:
    _setup_environment()
    _make_ground()
    _make_city_grid()
    _make_dhaka_districts()
    _make_traffic()
    _make_pedestrians()
    _make_player()
    _make_drivable_vehicle()
    var saved := GameSave.load_game()
    if saved.has("position"):
        $Player.position = saved["position"]
        $Player.rotation.y = saved.get("yaw", 0.0)
    if saved.has("vehicle_position"):
        $PlayerCar.position = saved["vehicle_position"]
        $PlayerCar.rotation.y = saved.get("vehicle_yaw", PI)
    _mission_completed = saved.get("first_mission_completed", false)
    var hud := _make_hud()
    var first_mission := _make_first_mission(hud)
    if _mission_completed:
        first_mission.set_completed()

func _process(delta: float) -> void:
    _autosave_timer += delta
    if _autosave_timer >= 8.0:
        _autosave_timer = 0.0
        _save_progress()

func _save_progress() -> void:
    var player := get_node_or_null("Player") as CharacterBody3D
    if player:
        var vehicle_position := Vector3(3.0, 0.0, 12.0)
        var vehicle_yaw := PI
        var vehicle := get_node_or_null("PlayerCar") as Node3D
        if is_instance_valid(vehicle):
            vehicle_position = vehicle.position
            vehicle_yaw = vehicle.rotation.y
        GameSave.save_game(player.position, player.rotation.y, _mission_completed, vehicle_position, vehicle_yaw)

func _on_first_mission_completed(_title: String, _reward: int) -> void:
    _mission_completed = true
    _save_progress()

func _setup_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    sky.sky_material = ProceduralSkyMaterial.new()
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.0
    sun.shadow_enabled = true
    add_child(sun)

func _make_ground() -> void:
    _box("Ground", Vector3(0, -0.2, 0), Vector3(260, 0.4, 260), Color(0.20, 0.34, 0.23))

func _make_city_grid() -> void:
    for i in range(-4, 5):
        _box("RoadHorizontal", Vector3(0, 0.02, i * 30.0), Vector3(260, 0.08, 9), Color(0.075, 0.085, 0.10))
        _box("RoadVertical", Vector3(i * 30.0, 0.025, 0), Vector3(9, 0.08, 260), Color(0.075, 0.085, 0.10))
        for j in range(-10, 11):
            _box("LaneMark", Vector3(j * 12.0, 0.07, i * 30.0), Vector3(4.5, 0.025, 0.13), Color(0.92, 0.82, 0.55))
            _box("LaneMark", Vector3(i * 30.0, 0.075, j * 12.0), Vector3(0.13, 0.025, 4.5), Color(0.92, 0.82, 0.55))

    var rng := RandomNumberGenerator.new()
    rng.seed = 20261223
    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) <= 1 and abs(z) <= 1:
                continue
            var block_center := Vector3(x * 30.0 + 15.0, 0, z * 30.0 + 15.0)
            for n in range(rng.randi_range(1, 3)):
                var height := rng.randf_range(10.0, 42.0)
                var size := Vector3(rng.randf_range(7.0, 12.0), height, rng.randf_range(7.0, 12.0))
                var offset := Vector3(rng.randf_range(-5.0, 5.0), height / 2.0, rng.randf_range(-5.0, 5.0))
                var tint := Color.from_hsv(rng.randf_range(0.52, 0.62), 0.16, rng.randf_range(0.48, 0.78))
                _box("CityBuilding", block_center + offset, size, tint)

    _box("CentralPlaza", Vector3(0, 0.12, 0), Vector3(20, 0.2, 20), Color(0.48, 0.50, 0.50))
    _box("PlazaFeature", Vector3(0, 0.55, 0), Vector3(3.5, 0.7, 3.5), Color(0.30, 0.58, 0.68))

func _make_dhaka_districts() -> void:
    # Buriganga-inspired waterfront: a broad river, embankment and launch terminal.
    _box("BurigangaWater", Vector3(-108, -0.02, 12), Vector3(30, 0.12, 240), Color(0.08, 0.30, 0.38))
    _box("RiverEmbankment", Vector3(-90.5, 0.35, 12), Vector3(4, 0.7, 240), Color(0.48, 0.45, 0.38))
    _box("SadarghatInspiredTerminal", Vector3(-82, 2.0, 15), Vector3(9, 4, 18), Color(0.72, 0.62, 0.43))
    _box("TerminalRoof", Vector3(-82, 4.2, 15), Vector3(11, 0.5, 20), Color(0.25, 0.28, 0.30))

    # Old Dhaka-inspired compact bazaar lanes and colourful low-rise shopfronts.
    for row in range(3):
        for col in range(4):
            var p := Vector3(-58 + col * 8.0, 0, -55 + row * 9.0)
            var shop_color: Color = [Color(0.72,0.38,0.22), Color(0.72,0.62,0.30), Color(0.30,0.48,0.42), Color(0.55,0.34,0.32)][(row + col) % 4]
            _box("OldDhakaBazaarShop", p + Vector3(0, 2.2, 0), Vector3(6.5, 4.4, 6.5), shop_color)
            _box("ShopAwning", p + Vector3(0, 3.0, 3.35), Vector3(6.2, 0.35, 0.35), Color(0.78, 0.18, 0.16))

    # Hatirjheel-inspired lake and a simple pedestrian bridge.
    _box("HatirjheelInspiredLake", Vector3(92, -0.02, -82), Vector3(58, 0.12, 92), Color(0.07, 0.34, 0.43))
    _box("LakeBridgeDeck", Vector3(92, 1.0, -82), Vector3(68, 1.0, 7), Color(0.58, 0.60, 0.59))
    for x in range(61, 124, 8):
        _box("BridgeRail", Vector3(float(x), 2.1, -86), Vector3(0.35, 1.2, 0.35), Color(0.82, 0.83, 0.80))
        _box("BridgeRail", Vector3(float(x), 2.1, -78), Vector3(0.35, 1.2, 0.35), Color(0.82, 0.83, 0.80))

    # Modern Dhaka-inspired business district with taller glass towers.
    for i in range(5):
        var h := 48.0 + float(i % 3) * 12.0
        var pos := Vector3(65 + float(i) * 13.0, h / 2.0, 66 + float((i % 2) * 12))
        _box("ModernDhakaTower", pos, Vector3(9, h, 10), Color(0.24, 0.43, 0.55))
        _box("TowerCrown", pos + Vector3(0, h / 2.0 + 0.5, 0), Vector3(9.5, 1.0, 10.5), Color(0.12, 0.18, 0.24))

    _box("DhakaDistrictSignBase", Vector3(0, 0.9, -28), Vector3(12, 1.8, 0.5), Color(0.10, 0.22, 0.18))

    # Lalbagh Fort-inspired walled courtyard and gate.
    _box("LalbaghFortCourtyard", Vector3(-72, 0.18, 76), Vector3(34, 0.35, 30), Color(0.70, 0.58, 0.43))
    _box("LalbaghFortNorthWall", Vector3(-72, 2.0, 91), Vector3(36, 4, 1.2), Color(0.72, 0.58, 0.42))
    _box("LalbaghFortSouthWall", Vector3(-72, 2.0, 61), Vector3(36, 4, 1.2), Color(0.72, 0.58, 0.42))
    _box("LalbaghFortWestWall", Vector3(-90, 2.0, 76), Vector3(1.2, 4, 30), Color(0.72, 0.58, 0.42))
    _box("LalbaghFortEastWall", Vector3(-54, 2.0, 76), Vector3(1.2, 4, 30), Color(0.72, 0.58, 0.42))
    _box("FortGate", Vector3(-72, 3.0, 61), Vector3(8, 6, 1.8), Color(0.60, 0.42, 0.30))

    # Ahsan Manzil-inspired pink palace facade.
    _box("AhsanManzilPalace", Vector3(-72, 5.0, -104), Vector3(27, 10, 13), Color(0.82, 0.52, 0.52))
    _box("AhsanManzilCentralDomeBase", Vector3(-72, 10.5, -104), Vector3(6, 1.0, 6), Color(0.86, 0.66, 0.62))
    _make_cylinder("AhsanManzilDome", Vector3(-72, 13.0, -104), 3.0, 4.0, 12, Color(0.72, 0.78, 0.78))
    for window_x in [-82.0, -76.0, -68.0, -62.0]:
        _box("PalaceWindow", Vector3(window_x, 5.8, -97.2), Vector3(1.5, 3.0, 0.25), Color(0.18, 0.28, 0.34))

    # Shaheed Minar-inspired memorial columns.
    _box("ShaheedMinarPlatform", Vector3(70, 0.3, -18), Vector3(24, 0.6, 18), Color(0.80, 0.78, 0.70))
    _make_cylinder("ShaheedMinarCenter", Vector3(70, 5.0, -18), 1.0, 9.0, 12, Color(0.92, 0.90, 0.84))
    _make_cylinder("ShaheedMinarLeft", Vector3(65, 3.6, -18), 0.7, 6.2, 12, Color(0.92, 0.90, 0.84))
    _make_cylinder("ShaheedMinarRight", Vector3(75, 3.6, -18), 0.7, 6.2, 12, Color(0.92, 0.90, 0.84))
    _make_cylinder("ShaheedMinarWingLeft", Vector3(61, 2.5, -18), 0.55, 4.0, 12, Color(0.92, 0.90, 0.84))
    _make_cylinder("ShaheedMinarWingRight", Vector3(79, 2.5, -18), 0.55, 4.0, 12, Color(0.92, 0.90, 0.84))

    # National Parliament-inspired geometric landmark, placed in a green civic district.
    _box("ParliamentLawn", Vector3(104, 0.08, 104), Vector3(58, 0.16, 46), Color(0.24, 0.40, 0.27))
    _box("ParliamentMainMass", Vector3(104, 4.0, 104), Vector3(28, 8, 24), Color(0.66, 0.68, 0.65))
    _make_cylinder("ParliamentOctagonalCore", Vector3(104, 7.0, 104), 10.0, 14.0, 8, Color(0.72, 0.73, 0.69))
    _make_cylinder("ParliamentRoofRing", Vector3(104, 14.2, 104), 11.0, 1.0, 8, Color(0.48, 0.53, 0.54))


func _make_traffic() -> void:
    # Lightweight, deterministic ambient traffic keeps the main avenues alive offline.
    var lanes := [
        {"z": -90.0, "start": -125.0, "end": 125.0, "direction": 1.0},
        {"z": -60.0, "start": 125.0, "end": -125.0, "direction": -1.0},
        {"z": 30.0, "start": -125.0, "end": 125.0, "direction": 1.0},
        {"z": 60.0, "start": 125.0, "end": -125.0, "direction": -1.0}
    ]
    var colors := [Color(0.78, 0.18, 0.12), Color(0.82, 0.72, 0.22), Color(0.18, 0.38, 0.68), Color(0.72, 0.72, 0.68)]
    for lane_index in range(lanes.size()):
        var lane: Dictionary = lanes[lane_index]
        for vehicle_index in range(3):
            var vehicle := Node3D.new()
            vehicle.name = "DhakaTraffic_%d_%d" % [lane_index, vehicle_index]
            vehicle.set_script(TRAFFIC_SCRIPT)
            vehicle.set("lane_z", lane["z"] + (1.4 if lane["direction"] > 0.0 else -1.4))
            vehicle.set("start_x", lane["start"])
            vehicle.set("end_x", lane["end"])
            vehicle.set("direction", lane["direction"])
            vehicle.set("cruise_speed", 5.5 + float((lane_index + vehicle_index) % 4) * 1.3)
            vehicle.set("body_color", colors[(lane_index + vehicle_index) % colors.size()])
            vehicle.set("auto_rickshaw", vehicle_index == 2)
            add_child(vehicle)


func _make_pedestrians() -> void:
    # Small offline ambient crowd on plazas and pedestrian areas, away from traffic lanes.
    var pedestrian_spots := [
        Vector3(-68, 0.0, -42), Vector3(-52, 0.0, -42),
        Vector3(-68, 0.0, -25), Vector3(-48, 0.0, -24),
        Vector3(18, 0.0, 16), Vector3(24, 0.0, 22),
        Vector3(78, 0.0, -104), Vector3(104, 0.0, -104),
        Vector3(-72, 0.0, 48), Vector3(92, 0.0, 92)
    ]
    var shirts := [
        Color(0.18, 0.38, 0.62), Color(0.55, 0.24, 0.18),
        Color(0.22, 0.48, 0.32), Color(0.62, 0.48, 0.20),
        Color(0.36, 0.30, 0.58)
    ]
    for index in range(pedestrian_spots.size()):
        var pedestrian := Node3D.new()
        pedestrian.name = "DhakaPedestrian_%02d" % index
        pedestrian.set_script(PEDESTRIAN_SCRIPT)
        pedestrian.position = pedestrian_spots[index]
        pedestrian.set("walk_speed", 0.85 + float(index % 4) * 0.16)
        pedestrian.set("patrol_radius", 3.0 + float(index % 3))
        pedestrian.set("shirt_color", shirts[index % shirts.size()])
        add_child(pedestrian)

func _make_drivable_vehicle() -> void:
    var vehicle := CharacterBody3D.new()
    vehicle.name = "PlayerCar"
    vehicle.set_script(DRIVABLE_VEHICLE_SCRIPT)
    vehicle.position = Vector3(3.0, 0.0, 12.0)
    vehicle.rotation.y = PI
    add_child(vehicle)

func _make_player() -> void:
    var player := CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.1, 12)
    player.add_to_group("player")
    add_child(player)

func _make_hud() -> CanvasLayer:
    var hud := CanvasLayer.new()
    hud.set_script(HUD_SCRIPT)
    hud.set("player_path", NodePath("../Player"))
    hud.name = "HUD"
    add_child(hud)
    return hud

func _make_first_mission(hud: CanvasLayer) -> Area3D:
    var mission := Area3D.new()
    mission.name = "FirstMissionCheckpoint"
    mission.set_script(load("res://scripts/mission.gd"))
    mission.position = Vector3(0, 1.0, -28)
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 5.0
    collision.shape = sphere
    mission.add_child(collision)
    mission.connect("completed", Callable(hud, "set_mission_completed"))
    mission.completed.connect(_on_first_mission_completed)
    add_child(mission)
    return mission


func _make_cylinder(label: String, position: Vector3, radius: float, height: float, sides: int, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = position
    var mesh := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = radius
    cylinder.bottom_radius = radius
    cylinder.height = height
    cylinder.radial_segments = sides
    mesh.mesh = cylinder
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.78
    mesh.material_override = material
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = radius
    shape.height = height
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _box(label: String, position: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = position
    var mesh := MeshInstance3D.new()
    var shape_mesh := BoxMesh.new()
    shape_mesh.size = size
    mesh.mesh = shape_mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.84
    mesh.material_override = material
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
