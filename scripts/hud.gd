extends CanvasLayer

@export var player_path: NodePath
var player: CharacterBody3D
var look_touch_id := -1
var last_look_pos := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var touch_sprinting := false
var mission_label: Label

func _ready() -> void:
    player = get_node_or_null(player_path)
    _build_ui()

func _process(_delta: float) -> void:
    if player:
        var keyboard := Vector2(
            float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
            float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
        )
        var movement := keyboard if keyboard.length() > 0.05 else joystick_vector
        player.set_move_input(movement)
        player.set_sprinting(touch_sprinting or Input.is_key_pressed(KEY_SHIFT))

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_SPACE and player and not is_instance_valid(player.get("driving_vehicle")):
            player.request_jump()
        elif event.keycode == KEY_E and player:
            player.toggle_nearby_vehicle()
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x > get_viewport().get_visible_rect().size.x * 0.48:
                look_touch_id = event.index
                last_look_pos = event.position
        elif event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id and player:
        player.look_by(event.position - last_look_pos)
        last_look_pos = event.position
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and player:
        player.look_by(event.relative)

func _build_ui() -> void:
    var title := Label.new()
    title.text = "PRYZEN: DHAKA CITY"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 24)
    add_child(title)

    var subtitle := Label.new()
    subtitle.text = "OFFLINE OPEN WORLD  |  DHAKA DISTRICT"
    subtitle.position = Vector2(26, 50)
    subtitle.add_theme_font_size_override("font_size", 13)
    add_child(subtitle)

    var hint := Label.new()
    hint.text = "WASD / left pad: MOVE     Drag right side: LOOK     E: ENTER / EXIT"
    hint.position = Vector2(24, 82)
    hint.add_theme_font_size_override("font_size", 14)
    add_child(hint)

    mission_label = Label.new()
    mission_label.text = "MISSION: Reach the central Dhaka checkpoint"
    mission_label.position = Vector2(24, 112)
    mission_label.add_theme_font_size_override("font_size", 17)
    add_child(mission_label)

    var jump := _make_button("JUMP", Vector2(1090, 570), Vector2(135, 72))
    jump.button_down.connect(_jump)
    var sprint := _make_button("SPRINT", Vector2(940, 630), Vector2(125, 58))
    sprint.button_down.connect(_start_sprint)
    sprint.button_up.connect(_stop_sprint)
    var vehicle_button := _make_button("ENTER / EXIT", Vector2(940, 550), Vector2(190, 64))
    vehicle_button.pressed.connect(_toggle_vehicle)
    var brake_button := _make_button("BRAKE", Vector2(1090, 650), Vector2(135, 64))
    brake_button.button_down.connect(_start_brake)
    brake_button.button_up.connect(_stop_brake)

    var pad := Control.new()
    pad.position = Vector2(28, 475)
    pad.size = Vector2(190, 190)
    pad.gui_input.connect(_on_pad_input)
    add_child(pad)

    var ring := Panel.new()
    ring.position = Vector2(15, 15)
    ring.size = Vector2(160, 160)
    var ring_style := StyleBoxFlat.new()
    ring_style.bg_color = Color(0.05, 0.08, 0.12, 0.34)
    ring_style.border_color = Color(0.8, 0.9, 1.0, 0.55)
    ring_style.set_border_width_all(2)
    ring_style.set_corner_radius_all(80)
    ring.add_theme_stylebox_override("panel", ring_style)
    ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
    pad.add_child(ring)
    var knob := _pad_knob()
    knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ring.add_child(knob)

func _make_button(text_value: String, pos: Vector2, button_size: Vector2) -> Button:
    var button := Button.new()
    button.text = text_value
    button.position = pos
    button.size = button_size
    button.add_theme_font_size_override("font_size", 19)
    add_child(button)
    return button

func _pad_knob() -> Control:
    var knob := Panel.new()
    knob.position = Vector2(55, 55)
    knob.size = Vector2(50, 50)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.35, 0.65, 0.95, 0.75)
    style.set_corner_radius_all(25)
    knob.add_theme_stylebox_override("panel", style)
    return knob

func _on_pad_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if not event.pressed:
            joystick_vector = Vector2.ZERO
        else:
            joystick_vector = ((event.position - Vector2(95, 95)) / 68.0).limit_length(1.0)
    elif event is InputEventScreenDrag:
        joystick_vector = ((event.position - Vector2(95, 95)) / 68.0).limit_length(1.0)
    elif event is InputEventMouseButton and not event.pressed:
        joystick_vector = Vector2.ZERO
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        joystick_vector = ((event.position - Vector2(95, 95)) / 68.0).limit_length(1.0)

func _start_sprint() -> void:
    touch_sprinting = true

func _stop_sprint() -> void:
    touch_sprinting = false

func _jump() -> void:
    if player and not is_instance_valid(player.driving_vehicle):
        player.request_jump()

func _toggle_vehicle() -> void:
    if player:
        player.toggle_nearby_vehicle()

func _start_brake() -> void:
    if player and is_instance_valid(player.driving_vehicle):
        player.driving_vehicle.call("set_handbrake", true)

func _stop_brake() -> void:
    if player and is_instance_valid(player.driving_vehicle):
        player.driving_vehicle.call("set_handbrake", false)

func set_mission_completed(title: String, reward: int) -> void:
    if mission_label:
        mission_label.text = "MISSION COMPLETE: %s  |  +৳%d" % [title, reward]
