extends CharacterBody2D


@onready var arrow: Sprite2D = $"Facing Direction"
@onready var wheel: Sprite2D = $"Steering Direction"

const SPEED = 300.0
const ACCELERATION = 30
const FRICTION = 50

var move_direction = Vector2.ZERO
var player_direction = Vector2.ZERO


func get_input() -> Vector2:
	var vector = move_direction
	
	vector.x += Input.get_action_strength("right") - Input.get_action_strength("left")
	vector.y += Input.get_action_strength("down") - Input.get_action_strength("up")
	
	return vector.normalized()
	
func accelerate(direction: Vector2) -> Vector2:
	return velocity.move_toward(direction * SPEED, ACCELERATION * Input.get_action_strength("accelerate"))

func friction() -> Vector2:
	return velocity.move_toward(Vector2.ZERO, FRICTION)


func _physics_process(delta: float) -> void:
	move_direction = get_input()
	
	if Input.get_action_strength("accelerate"):
		player_direction.x = cos(arrow.rotation)
		player_direction.y = sin(arrow.rotation)
		velocity = accelerate(player_direction)
	else:
		velocity = friction()
	
	wheel.rotation = move_toward_angle(wheel.rotation, move_direction.angle(), delta * 10)
	arrow.rotation = wheel.rotation / 10
	
	move_and_slide()
	
# FROM: https://forum.godotengine.org/t/smooth-rotation/135819
func move_toward_angle(value: float, target: float, delta: float) -> float:
	
	var diff := fmod(target - value, PI * 20)
	var dir := signf(diff)
	if absf(diff) > PI:
		dir = -dir
	
	print(value, target, diff)
	
	if absf(diff) > delta:
		return value + dir * delta
	else:
		return target
