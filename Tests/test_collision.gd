extends Node2D

const VIEW := Vector2(1060, 580)
const GREEN := Color("71f1bb")
const RED := Color("ff7982")
const MUTED := Color("9bb2cb")
const INK := Color("0c1424")
const TITLES := ["Вне зоны", "Вход", "Выход"]
const TIMES := [0.85, 3.75, 6.7]

@onready var player: CharacterBody2D = $Player
@onready var zone: Area2D = $Zone
@onready var replay: Button = $Replay
var events: Array[String] = []
var results: Array[bool] = []
var elapsed := 0.0
var inside := false
var done := false

func _ready() -> void:
	player.set_physics_process(false)
	zone.body_entered.connect(_contact.bind(true))
	zone.body_exited.connect(_contact.bind(false))
	get_viewport().size_changed.connect(_fit)
	_fit()
	var style := StyleBoxFlat.new()
	style.bg_color = GREEN
	style.set_corner_radius_all(10)
	replay.add_theme_stylebox_override("normal", style)
	replay.add_theme_color_override("font_color", INK)
	replay.pressed.connect(_restart)
	replay.hide()
	print("=== Проверка коллизии ===")

func _fit() -> void:
	var size := get_viewport_rect().size
	scale = Vector2.ONE * minf(size.x / VIEW.x, size.y / VIEW.y)
	position = (size - VIEW * scale) / 2.0

func _restart() -> void:
	if done:
		done = false
		get_tree().reload_current_scene()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		_restart()

func _contact(body: Node2D, entered: bool) -> void:
	if body == player:
		inside = entered
		events.append("body_entered" if entered else "body_exited")
		print(events.back(), "  ", snappedf(elapsed, 0.01), " s")
		queue_redraw()

func _physics_process(delta: float) -> void:
	if done:
		return
	elapsed += delta
	var t := clampf((elapsed - 1.0) / 5.2, 0.0, 1.0)
	player.position.x = lerpf(136.0, 924.0, t)
	player.sprite.play("right" if t > 0 and t < 1 else "idle")
	var step := results.size()
	if elapsed >= TIMES[step]:
		var expected := ["body_entered", "body_exited"].slice(0, step)
		var ok := events == expected and inside == (step == 1) and zone.overlaps_body(player) == inside
		results.append(ok)
		print("[PASS] " if ok else "[FAIL] ", TITLES[step])
		if results.size() == 3:
			done = true
			replay.show()
			print("Успешно: %d/3" % results.count(true))
	queue_redraw()

func _text(s: String, x: float, y: float, size: int, color: Color, width := -1.0) -> void:
	var align := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(ThemeDB.fallback_font, Vector2(x, y), s, align, width, size, color)

func _box(rect: Rect2, color: Color, radius := 10) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)

func _forest() -> void:
	for i in 50:
		draw_rect(Rect2(24, 96 + i * 5, 1012, 5), Color("182844").lerp(Color("556091"), i / 50.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 73
	for i in 78:
		draw_rect(Rect2(rng.randi_range(27, 1031), rng.randi_range(100, 228), 2, 2), Color("b6cbef"))
	for i in 5:
		draw_circle(Vector2(868, 162), 68 - i * 8, Color("ffefce12"))
	draw_circle(Vector2(868, 162), 32, Color("fff1cb"))
	for layer in 2:
		var col := Color("29395a") if layer == 0 else Color("15263e")
		for i in 29:
			var x := 48 + i * 34
			var h := rng.randi_range(66, 196) - layer * 40
			if abs(x - 868) < 60:
				h = minf(h, 108 - layer * 20)
			for j in 9:
				var w := 3 + j * 2
				draw_rect(Rect2(x - w, 320 - h + h * j / 9.0, w * 2, ceilf(h / 9.0) + 1), col)
	draw_rect(Rect2(24, 314, 1012, 96), Color("142037"))
	draw_rect(Rect2(24, 327, 1012, 39), Color("344561"))
	for i in 135:
		draw_rect(Rect2(rng.randi_range(26, 1013), rng.randi_range(329, 363), rng.randi_range(4, 20), 3), Color("485b76"))
	for x in range(34, 1026, 12):
		draw_rect(Rect2(x, 366, 4, rng.randi_range(3, 14)), Color("2a4057"))

func _draw() -> void:
	draw_rect(Rect2(-5000, -5000, 11060, 10580), INK)
	_text("Проверка коллизии", 28, 62, 34, Color.WHITE)
	var status := "Идёт проверка"
	if done:
		status = "Пройдено" if results.count(true) == 3 else "Есть ошибки"
	_text(status + "   %d / 3" % results.count(true), 774, 58, 21, RED if results.has(false) else GREEN, 260)
	_forest()
	var color := GREEN if inside else RED
	var rect: Rect2 = $Zone/CollisionShape2D.shape.get_rect()
	rect.position += zone.position
	draw_rect(rect, Color(color, 0.18))
	draw_rect(rect, color, false, 3)
	_box(Rect2(427, 124, 206, 38), color)
	_text("Игрок внутри" if inside else "Зона свободна", 427, 150, 18, INK, 206)
	draw_set_transform(Vector2(player.position.x, 344), 0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, 36, Color("08112099"))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(24, 410, 1012, 5), Color("283752"))
	draw_rect(Rect2(24, 410, 1012 * minf(elapsed / TIMES[2], 1.0), 5), GREEN)
	for i in 3:
		var x := 28 + i * 253
		var checked := i < results.size()
		var tint := MUTED
		var label := "Ожидание"
		if checked:
			tint = GREEN if results[i] else RED
			label = "Пройдено" if results[i] else "Ошибка"
		elif i == results.size():
			tint = Color("ffdc91")
			label = "Проверка…"
		_box(Rect2(x, 451, 236, 104), Color("172338"))
		_text("0%d" % (i + 1), x + 17, 491, 18, MUTED)
		_text(TITLES[i], x + 58, 491, 21, Color.WHITE)
		_text(label, x + 58, 528, 18, tint)
	if not done:
		_text("Автозапуск", 808, 510, 19, MUTED, 220)
#######
