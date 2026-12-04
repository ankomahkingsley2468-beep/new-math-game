extends CharacterBody3D

@export var move_speed := 5.5
@export var jump_velocity := 4.5
var gravity := 18.0

func _ready() -> void:
    _bind_key("move_forward", KEY_W)
    _bind_key("move_back", KEY_S)
    _bind_key("move_left", KEY_A)
    _bind_key("move_right", KEY_D)
    _bind_key("jump", KEY_SPACE)
    _bind_key("move_forward", KEY_UP)
    _bind_key("move_back", KEY_DOWN)
    _bind_key("move_left", KEY_LEFT)
    _bind_key("move_right", KEY_RIGHT)

func _bind_key(action_name: String, key_code: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var event := InputEventKey.new()
    event.physical_keycode = key_code
    InputMap.action_add_event(action_name, event)

func _physics_process(delta: float) -> void:
    var direction := Vector3.ZERO
    if Input.is_action_pressed("move_forward"):
        direction.z -= 1.0
    if Input.is_action_pressed("move_back"):
        direction.z += 1.0
    if Input.is_action_pressed("move_left"):
        direction.x -= 1.0
    if Input.is_action_pressed("move_right"):
        direction.x += 1.0
    direction = direction.normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    move_and_slide()
