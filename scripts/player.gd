extends CharacterBody3D

@export var walk_speed := 1.5
@export var sprint_speed := 3.5
@export var crouch_speed := 0.5
@export var mouse_sensitivity := 0.005
@onready var camera: Camera3D = $Camera3D
@onready var standing_collision_shape: CollisionShape3D = $CollisionShape3D
@onready var crouched_collision_shape: CollisionShape3D = $CollisionShape3D2
@onready var escape_menu: PanelContainer = $"../CanvasLayer/EscapeMenu"

var cam_standing_height: float
var cam_crouching_height: float

func _ready() -> void:
    cam_standing_height = camera.position.y
    cam_crouching_height = cam_standing_height - 0.7

    var player_save: Variant = SaveAndLoad.save_contents.get("loadable", {}).get("player", {})
    position = player_save.get("position")
    rotation.y = player_save.get("rotation")

func _input(event: InputEvent) -> void:
    # The visible pause popup handles Escape itself. The player only opens it.
    if event.is_action_pressed("escape") and not get_tree().paused:
        escape_menu.pause_game()
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("click") and not escape_menu.visible and not get_tree().paused:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        get_viewport().set_input_as_handled()

    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera.rotate_x(-event.relative.y * mouse_sensitivity)
        camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-89), deg_to_rad(89))

func _physics_process(delta: float) -> void:
    if get_tree().paused:
        velocity = Vector3.ZERO
        return

    # Add the gravity.
    if not is_on_floor():
        velocity += get_gravity() * delta

    # Get the input direction and handle the movement/deceleration.
    # As good practice, you should replace UI actions with custom gameplay actions.
    var input_dir := Input.get_vector("walk left", "walk right", "walk forward", "walk backward")
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

    var crouching := Input.is_action_pressed("crouch")
    var sprinting := Input.is_action_pressed("sprint") && not crouching
    var walking := not(crouching or sprinting)

    var speed := float(crouching) * crouch_speed + float(sprinting) * sprint_speed + float(walking) * walk_speed

    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = 0
        velocity.z = 0

    if crouching:
        crouched_collision_shape.disabled = false
        standing_collision_shape.disabled = true
        camera.position.y = move_toward(camera.position.y, cam_crouching_height, delta * 3)
    else:
        crouched_collision_shape.disabled = true
        standing_collision_shape.disabled = false
        camera.position.y = move_toward(camera.position.y, cam_standing_height, delta * 3)


    move_and_slide()
