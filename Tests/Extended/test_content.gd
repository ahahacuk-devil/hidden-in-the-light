extends GutTest

func _binding(action):
	assert_true(InputMap.has_action(action))
	assert_gt(InputMap.action_get_events(action).size(), 0, "Не назначено управление " + action)

func _timeline(key, signal_name = ""):
	var entries = ProjectSettings.get_setting("dialogic/directories/dtl_directory")
	var path = entries.get(key, "")
	assert_true(FileAccess.file_exists(path), key)
	if not path.is_empty():
		var text = FileAccess.get_file_as_string(path)
		assert_false(text.strip_edges().is_empty())
		if not signal_name.is_empty():
			assert_string_contains(text, '[signal arg="' + signal_name + '"]')

func test_menu_play():
	var menu = autofree(preload("res://menu/menu.tscn").instantiate())
	assert_true(menu.get_node("MarginContainer/VBoxContainer/play").pressed.is_connected(menu._on_play_pressed))

func test_menu_quit():
	var menu = autofree(preload("res://menu/menu.tscn").instantiate())
	assert_true(menu.get_node("MarginContainer/VBoxContainer/quit").pressed.is_connected(menu._on_play_2_pressed))

func test_main_scene():
	assert_true(ResourceLoader.exists(ProjectSettings.get_setting("application/run/main_scene"), "PackedScene"))

func test_binding_up():
	_binding("up")

func test_binding_down():
	_binding("down")

func test_binding_left():
	_binding("left")

func test_binding_right():
	_binding("right")

func test_binding_run():
	_binding("run")

func test_binding_dialog():
	_binding("dialog")

func test_binding_click():
	_binding("click")

func test_binding_dialogic_default_action():
	_binding("dialogic_default_action")

func test_dialogue_timeline():
	_timeline("timeline", "")

func test_dialogue_radio_girl():
	_timeline("RADIO_GIRL", "end_scene_radio1")

func test_dialogue_scary_radio():
	_timeline("Scary_radio", "home_to_world")

func test_dialogue_latter():
	_timeline("LATTER", "start_scary_radio")

func test_dialogue_no_latter():
	_timeline("no_latter", "")

func test_dialogue_girl_crying():
	_timeline("GIRL_CRYING", "")

