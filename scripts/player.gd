extends CharacterBody3D

@export var walk_speed := 1.5
@export var sprint_speed := 3.5
@export var crouch_speed := 0.5
@export var mouse_sensitivity := 0.005
@onready var camera: Camera3D = $Camera3D
@onready var standing_collision_shape: CollisionShape3D = $CollisionShape3D
@onready var crouched_collision_shape: CollisionShape3D = $CollisionShape3D2

var cam_standing_height: float
var cam_crouching_height: float

func _ready() -> void:
    cam_standing_height = camera.position.y
    cam_crouching_height = cam_standing_height - 0.7

func _unhandled_input(event: InputEvent) -> void:
    # Only look around while the cursor is captured
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera.rotate_x(-event.relative.y * mouse_sensitivity)
        camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-89), deg_to_rad(89))

    if event.is_action_pressed("grab"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event.is_action_pressed("escape"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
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
