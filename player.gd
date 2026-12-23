extends CharacterBody2D

#@export var speed = 100
const WALK_SPEED: float = 100.0
const RUN_SPEED: float = 170.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
func _physics_process(_delta: float) -> void:    
	var direction: Vector2 = _get_direction()    
	velocity = direction * _get_speed()    
	_update_animation(direction)    
	move_and_slide()
func player() -> void:    
	pass
	
func _get_direction() -> Vector2:    
	return Input.get_vector("left", "right", "up", "down")
	
func _get_speed() -> float:    
	if Input.is_action_pressed("run"):        
		return RUN_SPEED    
	return WALK_SPEED
	
func _get_vertical_name(dir_y: float) -> String:    
	if dir_y < 0.0:        
		return "up"    
	if dir_y > 0.0:        
		return "down"    
	return ""
	
func _get_horizontal_name(dir_x: float) -> String:    
	if dir_x < 0.0:        
		return "left"    
	if dir_x > 0.0:        
		return "right"    
	return ""
	
func _update_animation(direction: Vector2) -> void:    
	var v_dir: String = _get_vertical_name(direction.y)    
	var h_dir: String = _get_horizontal_name(direction.x)    
	var anim_name: String = v_dir + h_dir    
	if anim_name == "":        
		anim_name = "idle"    
	sprite.play(anim_name)

#func get_input():
#	var input_direction = Input.get_vector("left", "right", "up", "down")
	#if Input.is_action_pressed("right") and Input.is_action_pressed("down"):
	#	$AnimatedSprite2D.play("downright")
	#if Input.is_action_pressed("right") and Input.is_action_pressed("up"):
	#	$AnimatedSprite2D.play("upright")
	#if Input.is_action_pressed("left") and Input.is_action_pressed("down"):
#		$AnimatedSprite2D.play("downleft")
#	if Input.is_action_pressed("left") and Input.is_action_pressed("up"):
#		$AnimatedSprite2D.play("upleft")
#	if Input.is_action_pressed("up") and not Input.is_action_pressed("right") and not Input.is_action_pressed("left"):
#		$AnimatedSprite2D.play("up")
#	if Input.is_action_pressed("down") and not Input.is_action_pressed("right") and not Input.is_action_pressed("left"):
#		$AnimatedSprite2D.play("down")
#	if Input.is_action_pressed("right") and not Input.is_action_pressed("up") and not Input.is_action_pressed("down"):
	#	$AnimatedSprite2D.play("right")
	#if Input.is_action_pressed("left") and not Input.is_action_pressed("up") and not Input.is_action_pressed("down"):
	#	$AnimatedSprite2D.play("left")

	#velocity = input_direction * speed
	#if Input.is_action_just_pressed("run"):
	#	speed = 170
	#if Input.is_action_just_released("run"):
	#	speed = 100
		
	#if not input_direction :
	#	$AnimatedSprite2D.play("idle")
#func _physics_process(delta: float) -> void:
#	get_input()
#	move_and_slide()

#func player():
	#pass

signal damaged(amount: int)
signal defeated
var health := 100

func take_damage(amount: int) -> void:
	if health <= 0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	damaged.emit(amount)
	if health == 0:
		velocity = Vector2.ZERO
		set_physics_process(false)
		sprite.play("idle")
		modulate = Color("ff7777")
		defeated.emit()
