extends SceneTree

func _initialize() -> void:
	var demo = preload("res://Tests/test_monster_attack.tscn").instantiate()
	demo.completed.connect(func(errors: int): quit(1 if errors else 0))
	root.add_child.call_deferred(demo)
