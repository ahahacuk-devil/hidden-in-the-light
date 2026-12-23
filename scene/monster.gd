extends Node2D

@onready var area: Area2D = $AttackArea
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var target: CharacterBody2D

func _ready() -> void:
	area.body_entered.connect(_enter)
	area.body_exited.connect(_exit)
	sprite.animation_finished.connect(_finish)
	sprite.frame_changed.connect(_pose)

func _enter(body: Node2D) -> void:
	if not body is CharacterBody2D or not body.has_method("take_damage") or not body.has_method("player"):
		return
	if body.health <= 0 or is_instance_valid(target):
		return
	target = body
	sprite.flip_h = body.global_position.x > global_position.x
	sprite.stop()
	sprite.play("attack")

func _pose() -> void:
	if sprite.animation == &"attack":
		var direction := 1.0 if sprite.flip_h else -1.0
		sprite.position.x = direction * (32.0 if sprite.frame == 5 else -3.0 * sprite.frame)

func _exit(body: Node2D) -> void:
	if body == target:
		target = null

func _finish() -> void:
	if sprite.animation != &"attack":
		return
	var victim := target
	target = null
	sprite.play("idle")
	sprite.position = Vector2.ZERO
	if is_instance_valid(victim) and area.overlaps_body(victim):
		victim.take_damage(100)
