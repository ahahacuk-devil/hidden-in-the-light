extends SceneTree

var events: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var player: CharacterBody2D = preload("res://scene/player.tscn").instantiate()
	var outside := Vector2(200, 0)
	player.position = outside
	root.add_child(player)

	var zone := Area2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	zone.add_child(shape)
	zone.body_entered.connect(func(body):
		if body == player:
			events.append("enter"))
	zone.body_exited.connect(func(body):
		if body == player:
			events.append("exit"))
	root.add_child(zone)

	await _settle()
	var started_outside := events.is_empty() and not zone.overlaps_body(player)
	player.position = zone.position
	await _settle()
	var entered := events == ["enter"] and zone.overlaps_body(player)
	player.position = outside
	await _settle()
	var exited := events == ["enter", "exit"] and not zone.overlaps_body(player)

	if started_outside and entered and exited:
		print("PASS: player entered and exited Area2D")
		quit(0)
	else:
		print("FAIL: started_outside=", started_outside, " entered=", entered, " exited=", exited)
		quit(1)

func _settle() -> void:
	for i in 3:
		await physics_frame
#####
