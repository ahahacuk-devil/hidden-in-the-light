extends GutTest

var m
var p
func before_each():
	m = add_child_autofree(preload("res://scene/monster.tscn").instantiate())
	p = preload("res://scene/player.tscn").instantiate()
	p.position.x = -200
	add_child_autofree(p)
	await wait_physics_frames(3)

func _enter(x = -48):
	p.position.x = x
	await wait_physics_frames(4)

func test_no_contact():
	assert_null(m.target)
	assert_eq(m.sprite.animation, &"idle")
	assert_eq(p.health, 100)

func test_non_player():
	m._enter(add_child_autofree(CharacterBody2D.new()))
	assert_null(m.target)
	assert_eq(m.sprite.animation, &"idle")

func test_ignore_dead_player():
	p.take_damage(100)
	await _enter()
	assert_null(m.target)
	assert_eq(m.sprite.animation, &"idle")

func test_attack_faces_left():
	await _enter()
	assert_eq(m.target, p)
	assert_false(m.sprite.flip_h)

func test_attack_faces_right():
	await _enter(48)
	assert_eq(m.target, p)
	assert_true(m.sprite.flip_h)

func test_exit_clears_target():
	await _enter()
	assert_eq(m.target, p)
	await _enter(-200)
	assert_null(m.target)
	assert_eq(p.health, 100)

func test_other_exit_preserves_target():
	await _enter()
	m._exit(add_child_autofree(Node2D.new()))
	assert_eq(m.target, p)

func test_attack_does_not_loop():
	assert_false(m.sprite.sprite_frames.get_animation_loop("attack"))
	assert_gt(m.sprite.sprite_frames.get_frame_count("attack"), 1)

func test_reentry_starts_new_swing():
	await _enter()
	await _enter(-200)
	await _enter(48)
	assert_eq(m.target, p)
	assert_eq(m.sprite.animation, &"attack")
	assert_true(m.sprite.flip_h)

func test_returns_to_idle_after_hit():
	m.sprite.speed_scale = 5
	await _enter()
	await wait_physics_frames(32)
	assert_eq(p.health, 0)
	assert_null(m.target)
	assert_eq(m.sprite.animation, &"idle")
	assert_eq(m.sprite.position, Vector2.ZERO)

func test_target_removed_during_attack():
	m.sprite.speed_scale = 5
	await _enter()
	p.queue_free()
	await wait_physics_frames(32)
	assert_null(m.target)
	assert_eq(m.sprite.animation, &"idle")

