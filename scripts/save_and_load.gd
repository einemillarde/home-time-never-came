extends Node

enum WindowMode {
    WINDOWED,
    MAXIMISED,
    FULLSCREEN
}

const save_location := "user://save_file.json"
const default_save_contents: Dictionary = {
    loadable = {
        player = {
            position = Vector3(0.0, 1.8665009, 2.1835206),
            rotation = 0.0,
        }
    },
    settings = {
        master_volume = 100,
        window_mode = WindowMode.MAXIMISED,
        mouse_sensitivity = 0.005,
    }
}

var save_contents: Dictionary = default_save_contents.duplicate(true)

func _ready() -> void:
    load_file()

func update_save_contents() -> void:
    var current_scene := get_tree().current_scene
    if current_scene == null:
        return

    var player := current_scene.get_node_or_null("Player") as CharacterBody3D
    if player == null:
        return

    if not save_contents.has("loadable") or not save_contents.loadable is Dictionary:
        save_contents.loadable = {}
    save_contents.loadable.player = {
        position = player.position,
        rotation = player.rotation.y
    }

func save_file() -> bool:
    var file := FileAccess.open(save_location, FileAccess.WRITE)
    if not file:
        return false
    file.store_var(save_contents.duplicate())
    file.close()
    return true

func load_file() -> bool:
    if not FileAccess.file_exists(save_location):
        return false

    var file := FileAccess.open(save_location, FileAccess.READ)
    if file == null:
        push_error("Could not open save file for reading: %s" % FileAccess.get_open_error())
        return false

    var data: Variant = file.get_var()
    file.close()
    if not data is Dictionary:
        push_error("Save file does not contain a dictionary.")

    var loadable: Variant = data.get("loadable")
    if not loadable is Dictionary:
        push_error("Save file is missing its loadable data.")

    var settings: Variant = data.get("loadable")
    if not settings is Dictionary:
        push_error("Save file is missing its loadable data.")

    save_contents = default_save_contents.duplicate(true)
    save_contents.loadable = loadable
    save_contents.settings = settings
    return true
