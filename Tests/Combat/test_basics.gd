extends GutTest

var player

func before_each():
	player = add_child_autofree(preload("res://scene/player.tscn").instantiate())

func after_each():
	for action in ["right", "run", "dialog"]:
		Input.action_release(action)

func test_walk_and_stop():
	Input.action_press("right")
	await wait_physics_frames(4)
	assert_gt(player.position.x, 0.0)
	assert_eq(player.velocity, Vector2(100, 0))
	assert_eq(player.sprite.animation, &"right")
	Input.action_release("right")
	await wait_physics_frames(3)
	assert_eq(player.velocity, Vector2.ZERO)
	assert_eq(player.sprite.animation, &"idle")

func test_run_and_return_to_walk():
	Input.action_press("right")
	Input.action_press("run")
	await wait_physics_frames(3)
	assert_eq(player.velocity, Vector2(170, 0))
	Input.action_release("run")
	await wait_physics_frames(3)
	assert_eq(player.velocity, Vector2(100, 0))

func test_radio_zone_entry_and_exit():
	var radio = add_child_autofree(preload("res://texturi/radio.tscn").instantiate())
	radio.set_process(false)
	player.position.x = -300
	await wait_physics_frames(4)
	assert_false(radio._player_in_area)
	player.global_position = radio.get_node("Sprite2D/CollisionShape2D").global_position
	await wait_physics_frames(4)
	assert_true(radio._player_in_area)
	assert_false(radio._can_start_dialog())
	await get_tree().process_frame
	Input.action_press("dialog")
	assert_true(radio._can_start_dialog())
	Input.action_release("dialog")
	player.position.x = -300
	await wait_physics_frames(4)
	assert_false(radio._player_in_area)

func test_radio_unlocks_letter():
	var letter = add_child_autofree(preload("res://texturi/latter.tscn").instantiate())
	letter.set_process(false)
	assert_false(letter.signal_received)
	Dialogic.signal_event.emit("end_scene_radio1")
	assert_true(letter.signal_received)
