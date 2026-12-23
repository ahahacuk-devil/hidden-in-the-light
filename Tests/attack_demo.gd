extends Node2D

signal completed(errors: int)
signal checked(ok: bool, title: String, detail: String)
var autorun := true

const PLAYER := preload("res://scene/player.tscn")
const MONSTER := preload("res://scene/monster.tscn")
const GREEN := Color("71f1bb")
const RED := Color("ff7982")
var total := 0
var errors := 0
var heading := ""
var message := ""
var finished := false
var player: CharacterBody2D
var monster: Node2D
var radius := 0.0

func _ready() -> void:
	get_viewport().size_changed.connect(_resize)
	_resize()
	if not autorun:
		return
	print("=== ТЕСТ АТАКИ МОНСТРА ===")
	var start := Time.get_ticks_msec()
	var passed := 0
	var cases := [false, true]
	for dodge in cases:
		var before := errors
		await run_case(dodge)
		if errors == before:
			passed += 1
	finished = true
	heading = "Успешно: %d / %d     Ошибок: %d" % [total - errors, total, errors]
	message = "Повторить — R"
	print("\n=== РЕЗУЛЬТАТЫ ===")
	print("Всего проверок: ", total)
	print("Успешно: ", total - errors)
	print("Ошибок: ", errors)
	print("\nTotals\n------")
	print("Scripts               1")
	print("Tests             %5d" % cases.size())
	print("Passing Tests     %5d" % passed)
	print("Asserts           %5d" % total)
	print("Time          %8.3fs" % ((Time.get_ticks_msec() - start) / 1000.0))
	print("\n---- All tests passed! ----" if errors == 0 else "\n---- Tests failed! ----")
	queue_redraw()
	completed.emit(errors)

func _resize() -> void:
	var size := get_viewport_rect().size
	$Camera2D.zoom = Vector2.ONE * minf(size.x / 550.0, size.y / 310.0)

func _check(ok: bool, title: String, detail := "") -> void:
	total += 1
	checked.emit(ok, title, detail)
	if autorun:
		print("[PASS] " if ok else "[FAIL] ", title)
	if not ok:
		errors += 1
		if detail != "":
			print(detail)

func run_case(dodge: bool) -> void:
	heading = "Сценарий 2. Игрок уходит от удара" if dodge else "Сценарий 1. Игрок остаётся в зоне"
	print("\n", heading)
	player = PLAYER.instantiate()
	player.position = Vector2(-165, 0)
	add_child(player)
	player.set_physics_process(false)
	monster = MONSTER.instantiate()
	monster.position = Vector2(48, 0)
	var area: Area2D = monster.get_node("AttackArea")
	var anim: AnimatedSprite2D = monster.get_node("AnimatedSprite2D")
	radius = area.get_node("CollisionShape2D").shape.radius
	var log := {entered=false, started=false, ended=false, escaped=false, early=false, damage=0, defeats=0}
	# Register observers before the monster connects its damage callback.
	area.body_entered.connect(func(body):
		if body == player:
			log.entered = true)
	area.body_exited.connect(func(body):
		if body == player and log.started and not log.ended:
			log.escaped = true)
	anim.animation_changed.connect(func():
		if anim.animation == &"attack" and log.entered:
			log.started = true)
	anim.animation_finished.connect(func():
		if anim.animation == &"attack" and log.started:
			log.ended = true)
	player.damaged.connect(func(amount):
		log.damage += amount
		if not log.ended:
			log.early = true)
	player.defeated.connect(func():
		log.defeats += 1
		if not log.ended:
			log.early = true)
	add_child(monster)
	var elapsed := 0.0
	var after := 0.0
	var attack_time := 0.0
	while elapsed < 6.0:
		await get_tree().physics_frame
		var dt := 1.0 / Engine.physics_ticks_per_second
		elapsed += dt
		if log.started:
			attack_time += dt
		if not log.ended and player.health != 100:
			log.early = true
		var retreat := dodge and attack_time >= 0.6
		var goal := -165.0 if retreat or elapsed < 0.4 else -10.0
		var x := player.position.x
		player.position.x = move_toward(x, goal, 140.0 * dt)
		player.sprite.play("idle" if x == player.position.x else ("left" if retreat else "right"))
		message = "Подход к монстру"
		if log.started:
			message = "Замах" if not log.escaped else "Игрок вышел из зоны"
		if log.ended:
			after += dt
			message = "Поражение" if log.defeats else "Удар завершён"
		queue_redraw()
		if after >= 1.3:
			break
	_check(log.entered, "Игрок вошёл в зону коллизии")
	_check(log.started and log.ended, "Запущена и завершена анимация атаки")
	var damage_info := "Ожидалось: %d урона. Получено: %d. HP: %d" % [0 if dodge else 100, log.damage, player.health]
	if dodge:
		_check(log.escaped and log.ended and not area.overlaps_body(player), "Игрок вышел до завершения атаки")
		_check(log.damage == 0 and player.health == 100, "Урон отсутствует", damage_info)
		_check(log.defeats == 0, "Поражение не наступило", "Поражений: %d" % log.defeats)
	else:
		_check(log.ended and not log.early, "До завершения атаки урона и поражения нет")
		_check(log.ended and not log.early and log.damage == 100 and player.health == 0, "После завершения атаки нанесено 100 урона", damage_info)
		_check(log.defeats == 1, "Поражение вызвано ровно один раз", "Поражений: %d" % log.defeats)
	if not dodge:
		monster.queue_free()
		player.queue_free()
		await get_tree().process_frame

func _unhandled_key_input(event: InputEvent) -> void:
	if finished and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()

func _draw() -> void:
	draw_rect(Rect2(-2000,-2000,4000,4000), Color("10192b"))
	if not is_instance_valid(monster) or not is_instance_valid(player):
		return
	draw_circle(monster.position, radius, Color("ff798221"))
	draw_circle(monster.position, radius, RED, false, 1.5)
	draw_line(Vector2(-230, 23), Vector2(230, 23), Color("4a5a7a"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(-270,-111), heading, HORIZONTAL_ALIGNMENT_CENTER, 540, 19, RED if errors else Color.WHITE)
	draw_string(font, player.position + Vector2(-44,-33), "%d HP" % player.health, HORIZONTAL_ALIGNMENT_CENTER, 88, 12, GREEN if player.health else RED)
	draw_string(font, Vector2(-270,120), message, HORIZONTAL_ALIGNMENT_CENTER, 540, 17, GREEN if player.health else RED)
