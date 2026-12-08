extends Control

@onready var new_game_warning_popup: PanelContainer = $NewGameWarningPopup
@onready var options_menu: PanelContainer = $OptionsMenu

func _ready() -> void:
    new_game_warning_popup.hide()

func _on_new_game_btn_pressed() -> void:
    if SaveAndLoad.save_contents == SaveAndLoad.default_save_contents:
        get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
    else:
        new_game_warning_popup.show()


func _on_continue_btn_pressed() -> void:
    get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")


func _on_help_btn_pressed() -> void:
    pass # Replace with function body.


func _on_options_btn_pressed() -> void:
    options_menu.show()


func _on_quit_btn_pressed() -> void:
   get_tree().quit()


func _on_confirm_btn_pressed() -> void:
    SaveAndLoad.save_contents = SaveAndLoad.default_save_contents.duplicate(true)
    if not SaveAndLoad.save_file():
        print("Failed to save")
    else:
        print("Save location: ", ProjectSettings.globalize_path(SaveAndLoad.save_location))
    get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")


func _on_back_btn_pressed() -> void:
    new_game_warning_popup.hide()
