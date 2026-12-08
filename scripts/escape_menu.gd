extends PanelContainer

@onready var options_menu: PanelContainer = $"../OptionsMenu"

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        SaveAndLoad.update_save_contents()
        if not SaveAndLoad.save_file():
            push_error("Could not save before closing the game.")
            return
        get_tree().quit()

func _ready() -> void:
    get_tree().set_auto_accept_quit(false)
    process_mode = Node.PROCESS_MODE_ALWAYS
    hide()

func _input(event: InputEvent) -> void:
    if visible and event.is_action_pressed("escape") and not options_menu.visible:
        resume_game()
        get_viewport().set_input_as_handled()

func pause_game() -> void:
    get_tree().paused = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    show()

func resume_game() -> void:
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    hide()


func _on_resume_btn_pressed() -> void:
    resume_game()


func _on_quit_btn_pressed() -> void:
    SaveAndLoad.update_save_contents()
    if not SaveAndLoad.save_file():
        push_error("Could not save before returning to the start screen.")
        return
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    get_tree().change_scene_to_file("res://scenes/start_screen.tscn")


func _on_options_btn_pressed() -> void:
    options_menu.show()


func _on_help_btn_pressed() -> void:
    pass # Replace with function body.
