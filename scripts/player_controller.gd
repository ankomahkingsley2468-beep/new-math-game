extends CharacterBody3D

@export var move_speed := 5.5
@export var jump_velocity := 4.5
var gravity := 18.0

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
