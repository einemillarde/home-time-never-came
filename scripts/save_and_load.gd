extends Node

const save_location := "user://save_file.json"
const default_save_contents: Dictionary = {
    "loadable": {
        "player": {
            "position": [0.0, 0.0, 0.0],
            "rotation": 0.0
        }
    }
}

var save_contents: Dictionary = default_save_contents.duplicate(true)

func _save() -> bool:
    var file := FileAccess.open(save_location, FileAccess.WRITE)
    if not file:
        return false
    file.store_var(save_contents.duplicate())
    file.close()
    return true

func _load() -> bool:
    if FileAccess.file_exists(save_location):
        var file := FileAccess.open(save_location, FileAccess.READ)
        var data: Dictionary = file.get_var()
        file.close()

        save_contents.loadable = data.loadable
        return true
    else:
        return false
