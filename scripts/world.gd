extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")

func _ready() -> void:
    _setup_environment()
    _make_ground()
    _make_city_grid()
    _make_dhaka_districts()
    _make_player()
    _make_hud()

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
            var shop_color := [Color(0.72,0.38,0.22), Color(0.72,0.62,0.30), Color(0.30,0.48,0.42), Color(0.55,0.34,0.32)][(row + col) % 4]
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

func _make_player() -> void:
    var player := CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.1, 12)
    add_child(player)

func _make_hud() -> void:
    var hud := CanvasLayer.new()
    hud.set_script(HUD_SCRIPT)
    hud.set("player_path", NodePath("../Player"))
    add_child(hud)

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
