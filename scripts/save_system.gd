extends Node

const SAVE_PATH := "user://pryzen_save.cfg"

func save_game(player_position: Vector3, player_yaw: float, mission_completed: bool) -> void:
    var config := ConfigFile.new()
    config.set_value("player", "position", player_position)
    config.set_value("player", "yaw", player_yaw)
    config.set_value("progress", "first_mission_completed", mission_completed)
    config.set_value("meta", "version", 1)
    var error := config.save(SAVE_PATH)
    if error != OK:
        push_warning("PRYZEN save failed: %s" % error_string(error))

func load_game() -> Dictionary:
    var config := ConfigFile.new()
    if config.load(SAVE_PATH) != OK:
        return {}
    return {
        "position": config.get_value("player", "position", Vector3(0, 1.1, 12)),
        "yaw": config.get_value("player", "yaw", 0.0),
        "first_mission_completed": config.get_value("progress", "first_mission_completed", false)
    }
