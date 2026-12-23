extends GutTest

func _route(room, door):
	var scene = load("res://scenes/" + room + ".tscn")
	assert_not_null(scene)
	if scene == null:
		return
	var house = autofree(scene.instantiate())
	var gate = house.get_node(door)
	assert_true(gate.body_entered.is_connected(gate._on_body_entered))
	var path = gate.next_scene_path
	assert_true(not path.is_empty() and ResourceLoader.exists(path, "PackedScene"), room + "/" + door + " — неверный next_scene_path: " + path)
	var active := false
	for child in gate.get_children():
		if child is CollisionShape2D and child.shape != null and not child.disabled:
			active = true
	assert_true(active, "У телепорта нет активной формы коллизии")

func test_ignores_non_player():
	var gate = autofree(preload("res://teleport/teleport.tscn").instantiate())
	gate._on_body_entered(autofree(Node2D.new()))
	assert_false(gate._is_teleporting)
	assert_false(gate._is_player(null))

func test_accepts_player():
	var gate = autofree(preload("res://teleport/teleport.tscn").instantiate())
	assert_true(gate._is_player(autofree(preload("res://scene/player.tscn").instantiate())))

func test_repeated_entry_blocked():
	var gate = autofree(preload("res://teleport/teleport.tscn").instantiate())
	gate._is_teleporting = true
	gate._on_body_entered(autofree(preload("res://scene/player.tscn").instantiate()))
	assert_true(gate._is_teleporting)

func test_house_teleport():
	_route("house", "teleport")

func test_house_teleport2():
	_route("house", "teleport2")

func test_house2_teleport():
	_route("house2", "teleport")

func test_house3_teleport():
	_route("house3", "teleport")

func test_house3copy_teleport():
	_route("HOUSE3COPY", "teleport")

func test_house_all_copy_teleport():
	_route("HOUSE_ALL_COPY", "teleport")

func test_house_all_copy_teleport2():
	_route("HOUSE_ALL_COPY", "teleport2")

func test_world_teleport():
	_route("world", "teleport")


