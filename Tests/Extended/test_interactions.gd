extends GutTest

var radio
var letter
var p
var other
func before_each():
	radio = add_child_autofree(preload("res://texturi/radio.tscn").instantiate())
	letter = add_child_autofree(preload("res://texturi/latter.tscn").instantiate())
	radio.set_process(false)
	letter.set_process(false)
	letter.position.x = 500
	p = preload("res://scene/player.tscn").instantiate()
	p.position.x = -500
	add_child_autofree(p)
	other = autofree(Node2D.new())

func after_each():
	Input.action_release("dialog")

func _visit(item):
	p.global_position = item.get_node("Sprite2D").get_child(1).global_position
	await wait_physics_frames(4)

func test_radio_out_of_range():
	Input.action_press("dialog")
	assert_false(radio._can_start_dialog())

func test_radio_requires_action():
	await _visit(radio)
	assert_true(radio._player_in_area)
	assert_false(radio._can_start_dialog())

func test_radio_press_nearby():
	await _visit(radio)
	await get_tree().process_frame
	Input.action_press("dialog")
	assert_true(radio._can_start_dialog())

func test_radio_hold_no_repeat():
	await _visit(radio)
	Input.action_press("dialog")
	await wait_physics_frames(4)
	assert_false(radio._can_start_dialog())

func test_radio_exit():
	await _visit(radio)
	assert_true(radio._player_in_area)
	p.position.x = -500
	await wait_physics_frames(4)
	assert_false(radio._player_in_area)

func test_radio_filters_bodies():
	assert_false(radio._is_player(null))
	radio._on_sprite_2d_body_entered(other)
	assert_false(radio._player_in_area)
	radio._on_sprite_2d_body_entered(p)
	radio._on_sprite_2d_body_exited(other)
	assert_true(radio._player_in_area)

func test_radio_story():
	assert_eq(radio.dialog_name, "RADIO_GIRL")

func test_letter_entry():
	await _visit(letter)
	assert_true(letter.player_in_area)
	assert_false(radio._player_in_area)

func test_letter_exit():
	await _visit(letter)
	assert_true(letter.player_in_area)
	await _visit(radio)
	assert_false(letter.player_in_area)

func test_letter_non_player():
	letter._on_sprite_2d_body_entered(other)
	assert_false(letter.player_in_area)
	letter._on_sprite_2d_body_entered(p)
	letter._on_sprite_2d_body_exited(other)
	assert_true(letter.player_in_area)

func test_letter_initially_locked():
	assert_false(letter.signal_received)

func test_letter_ignores_unrelated_signal():
	letter._on_dialogic_signal("other")
	assert_false(letter.signal_received)

func test_radio_unlocks_letter():
	Dialogic.signal_event.emit("end_scene_radio1")
	assert_true(letter.signal_received)

func test_letter_keeps_progress_on_exit():
	await _visit(letter)
	Dialogic.signal_event.emit("end_scene_radio1")
	await _visit(radio)
	assert_false(letter.player_in_area)
	assert_true(letter.signal_received)


