extends CharacterBody2D


@onready var arrow: Sprite2D = $"Facing Direction"
@onready var wheel: Sprite2D = $"Steering Direction"

const SPEED = 300.0
const ACCELERATION = 30
const FRICTION = 50
const ROTATION_SPEED = 0.5

# in radians
var rotation_angle: float = 0
var move_direction = Vector2.ZERO
var player_direction = Vector2.ZERO


func get_input(delta: float) -> float:
	var current = absf(fmod(rotation_angle, PI / 5) * 10)

	if (0 <= current && current <= PI / 2):
		rotation_angle -= Input.get_action_strength("up") * delta * ROTATION_SPEED
		rotation_angle += Input.get_action_strength("left") * delta * ROTATION_SPEED

	elif (PI / 2 <= current && current <= PI):
		rotation_angle -= Input.get_action_strength("left") * delta * ROTATION_SPEED
		rotation_angle += Input.get_action_strength("down") * delta * ROTATION_SPEED

	elif (PI <= current && current <= 3 * PI / 2):
		rotation_angle -= Input.get_action_strength("down") * delta * ROTATION_SPEED
		rotation_angle += Input.get_action_strength("right") * delta * ROTATION_SPEED

	elif (3 * PI / 2 <= current && current <= PI * 2):
		rotation_angle -= Input.get_action_strength("right") * delta * ROTATION_SPEED
		rotation_angle += Input.get_action_strength("up") * delta * ROTATION_SPEED
		
	return rotation_angle

func accelerate(direction: Vector2) -> Vector2:
	return velocity.move_toward(direction * SPEED, ACCELERATION * Input.get_action_strength("accelerate"))

func friction() -> Vector2:
	return velocity.move_toward(Vector2.ZERO, FRICTION)


func _process(delta: float) -> void:
	var angle = get_input(delta)
	if Input.get_action_strength("accelerate"):
		player_direction.x = cos(arrow.rotation)
		player_direction.y = sin(arrow.rotation)
		velocity = accelerate(player_direction)
	else:
		velocity = friction()


	wheel.rotation = fmod(angle, PI / 5) * 10
	arrow.rotation = angle

	move_and_slide()

# FROM: https://forum.godotengine.org/t/smooth-rotation/135819
func move_toward_angle(value: float, target: float, delta: float) -> float:
	var diff := fmod(target - value, PI * 20)
	var dir := signf(diff)
	if absf(diff) > PI:
		dir = -dir

	if absf(diff) > delta:
		return value + dir * delta
	else:
		return target
