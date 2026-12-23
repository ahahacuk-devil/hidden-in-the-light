extends GutTest

const DEMO := preload("res://Tests/test_monster_attack.tscn")

func _run_attack(dodge: bool) -> void:
	var scene = DEMO.instantiate()
	scene.autorun = false
	scene.checked.connect(func(ok: bool, title: String, detail: String):
		assert_true(ok, title if ok or detail.is_empty() else title + " — " + detail))
	add_child_autofree(scene)
	await scene.run_case(dodge)
	if scene.total != 5:
		fail_test("Ожидалось пять проверок сценария, выполнено %d" % scene.total)

func test_player_stays_until_impact() -> void:
	await _run_attack(false)

func test_player_escapes_before_impact() -> void:
	await _run_attack(true)
