extends GutTest

var p

func before_each():
	p = add_child_autofree(preload("res://scene/player.tscn").instantiate())

func after_each():
	for key in ["up","down","left","right","run"]:
		Input.action_release(key)

func _drive(keys, vector, anim, speed = 100.0):
	for key in keys:
		Input.action_press(key)
	await wait_physics_frames(3)
	assert_almost_eq(p.velocity, vector.normalized() * speed, Vector2(0.01,0.01))
	assert_eq(str(p.sprite.animation), anim)
	assert_true(p.sprite.is_playing())
	assert_gt(p.sprite.sprite_frames.get_frame_count(anim), 0)

func test_stationary():
	await _drive([], Vector2.ZERO, "idle")

func test_horizontal_cancel():
	await _drive(["left","right"], Vector2.ZERO, "idle")

func test_vertical_cancel():
	await _drive(["up","down"], Vector2.ZERO, "idle")

func test_release_stops():
	Input.action_press("left")
	await wait_physics_frames(3)
	assert_lt(p.position.x, 0.0)
	Input.action_release("left")
	await _drive([], Vector2.ZERO, "idle")

func test_release_run_returns_to_walk():
	Input.action_press("run")
	Input.action_press("up")
	await wait_physics_frames(3)
	assert_eq(p.velocity.y, -170.0)
	Input.action_release("run")
	await _drive([], Vector2.UP, "up")

func test_wall_stops_body():
	var wall = StaticBody2D.new()
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(10,100)
	wall.position.x = 24
	wall.add_child(shape)
	add_child_autofree(wall)
	Input.action_press("right")
	await wait_physics_frames(18)
	assert_gt(p.position.x, 0.0)
	assert_lt(p.position.x, 10.0)
	assert_gt(p.get_slide_collision_count(), 0)

func test_walk_left():
	await _drive(["left"], Vector2(-1,0), "left", 100.0)

func test_run_left():
	await _drive(["left","run"], Vector2(-1,0), "left", 170.0)

func test_walk_right():
	await _drive(["right"], Vector2(1,0), "right", 100.0)

func test_run_right():
	await _drive(["right","run"], Vector2(1,0), "right", 170.0)

func test_walk_up():
	await _drive(["up"], Vector2(0,-1), "up", 100.0)

func test_run_up():
	await _drive(["up","run"], Vector2(0,-1), "up", 170.0)

func test_walk_upleft():
	await _drive(["left","up"], Vector2(-1,-1), "upleft", 100.0)

func test_run_upleft():
	await _drive(["left","up","run"], Vector2(-1,-1), "upleft", 170.0)

func test_walk_upright():
	await _drive(["right","up"], Vector2(1,-1), "upright", 100.0)

func test_run_upright():
	await _drive(["right","up","run"], Vector2(1,-1), "upright", 170.0)

func test_walk_down():
	await _drive(["down"], Vector2(0,1), "down", 100.0)

func test_run_down():
	await _drive(["down","run"], Vector2(0,1), "down", 170.0)

func test_walk_downleft():
	await _drive(["left","down"], Vector2(-1,1), "downleft", 100.0)

func test_run_downleft():
	await _drive(["left","down","run"], Vector2(-1,1), "downleft", 170.0)

func test_walk_downright():
	await _drive(["right","down"], Vector2(1,1), "downright", 100.0)

func test_run_downright():
	await _drive(["right","down","run"], Vector2(1,1), "downright", 170.0)

