extends CharacterBody2D

const gravity : int = 1000
const max_vel : int = 600
const flap_speed : int = -500
var flying : bool = false
var falling : bool = false
const start_pos = Vector2(100, 400)

# Runs on node first start
func _ready():
	reset()

func reset():
	falling = false
	flying = false
	position = start_pos
	set_rotation(0)
	
func _physics_process(delta):
	if flying or falling:
		velocity.y += gravity * delta
		if velocity.y > max_vel:
			velocity.y = max_vel
		if flying:
			set_rotation(deg_to_rad(velocity.y * 0.05))
			$AnimatedSprite2D.play()
		elif falling:
			set_rotation(PI/2)
		move_and_collide(velocity * delta)
	else:
		$AnimatedSprite2D.stop()
		
		
func flap():
	velocity.y = flap_speed
