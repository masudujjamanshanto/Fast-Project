extends Area3D

signal completed(title: String, reward: int)

@export var mission_title := "First Steps in Dhaka"
@export var reward := 250
var _completed := false

func _ready() -> void:
    body_entered.connect(_on_body_entered)

func set_completed() -> void:
    _completed = true

func _on_body_entered(body: Node3D) -> void:
    if _completed or not body.is_in_group("player"):
        return
    _completed = true
    completed.emit(mission_title, reward)
