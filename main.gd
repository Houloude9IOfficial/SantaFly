extends Node

@export var breaker_scene : PackedScene

var game_running : bool
var game_over : bool
var scroll
var score
const scroll_speed : int = 4
var screen_size : Vector2i
var ground_height : int
var breakers : Array
const breaker_delay : int = 100
const breaker_range : int = 200


# Called when the node enters the scene tree for the first time.
func _ready():
	screen_size = Vector2i(get_viewport().get_visible_rect().size)
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$ScoreLabel.text = str(score)
	$GameOver.hide()
	for breaker in breakers:
		breaker.queue_free()
	breakers.clear()
	generate_breakers()
	$Santa.reset()
	
func _input(event):
	if (game_over == false):
		if event is InputEventMouseButton:
			if (event.button_index == MOUSE_BUTTON_LEFT && event.is_pressed()):
				if (game_running == false):
					start_game()
				else:
					if $Santa.flying:
						$Santa.flap()
						check_top()
						
func start_game():
	game_running = true
	$Santa.flying = true
	$Santa.flap()
	$BreakerTimer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if game_running == true:
		scroll += scroll_speed

		if scroll >= screen_size.x:
			scroll = 0

		$Ground.position.x = -scroll
		
		for breaker in breakers:
			breaker.position.x -=scroll_speed


func _on_breaker_timer_timeout():
	generate_breakers()
	
func generate_breakers():
	var breaker = breaker_scene.instantiate()
	breaker.position.x = screen_size.x + breaker_delay
	breaker.position.y = (screen_size.y - ground_height)/2 + randi_range(-breaker_range, breaker_range)
	breaker.hit.connect(santa_hit)
	breaker.scored.connect(scored)
	add_child(breaker)
	breakers.append(breaker)
	
func scored():
	score += 1
	$ScoreLabel.text = str(score)

func check_top():
	if $Santa.position.y < 0:
		$Santa.falling = true
		stop_game()
	
func stop_game():
	$BreakerTimer.stop()
	$GameOver.show()
	$Santa.flying = false
	game_running = false
	game_over = true
	
func santa_hit():
	$Santa.falling = true
	stop_game()


func _on_ground_hit():
	$Santa.falling = false
	stop_game()


func _on_game_over_restart():
	new_game()
