extends CanvasLayer

const GREEN := Color("58e787")
const RED := Color("ff707d")
const GOLD := Color("f6dc58")
const WHITE := Color("ededee")
const MUTED := Color("bababc")
const OWL := preload("res://addons/gut/images/GutIconV2_no_shine.png")
const MONO := preload("res://addons/gut/fonts/AnonymousPro-Bold.ttf")
var canvas := Node2D.new()
var gut := GutMain.new()
var result := {}
var names := PackedStringArray()
var current := ""
var completed := 0
var details := false
var page := 0
var duration := 0.0

func _ready():
	add_child(canvas)
	canvas.draw.connect(_render)
	get_viewport().size_changed.connect(_fit)
	_fit()
	call_deferred("_start")

func _fit():
	var size := get_viewport().get_visible_rect().size
	canvas.scale = Vector2.ONE * minf(size.x / 1100, size.y / 620)
	canvas.position = (size - canvas.scale * Vector2(1100,620)) / 2
	canvas.queue_redraw()

func _start():
	add_child(gut)
	gut.start_test.connect(func(test_name):
		current = str(test_name)
		canvas.queue_redraw())
	gut.end_test.connect(func():
		completed += 1
		canvas.queue_redraw())
	gut.end_run.connect(_finish)
	gut.add_directory("res://Tests/Combat")
	gut.test_scripts()

func _finish():
	duration = gut.get_elapsed_time()
	result = gut.get_summary().get_totals()
	for suite in gut.get_test_collector().scripts:
		for test in suite.tests:
			if test.was_run and not test.is_passing():
				names.append(test.name)
	canvas.queue_redraw()

func _unhandled_key_input(event):
	if result.is_empty() or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_R:
			get_tree().reload_current_scene()
		KEY_SPACE:
			details = not details
		KEY_RIGHT:
			page = mini(page + 1, maxi(0, ceili(names.size()/10.0)-1))
		KEY_LEFT:
			page = maxi(0, page - 1)
	canvas.queue_redraw()

func _line(text, x, y, size, color, width = -1, align = HORIZONTAL_ALIGNMENT_LEFT, font = MONO):
	canvas.draw_string(font, Vector2(x,y), str(text), align, width, size, color)

func _render():
	canvas.draw_rect(Rect2(-6000,-6000,13000,13000), Color("171718"))
	canvas.draw_rect(Rect2(18,16,1064,588), Color("252526"))
	_line("Godot Unit Testing", 18, 83, 54, Color("d247c1"), 1064, HORIZONTAL_ALIGNMENT_CENTER, ThemeDB.fallback_font)
	_line("*** Run Summary ***", 60, 137, 31, GOLD)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(832,604),Vector2(1082,354),Vector2(1082,604)]), Color.WHITE)
	canvas.draw_texture_rect(OWL, Rect2(938,470,131,118), false)
	if result.is_empty():
		_line("Running tests...", 60, 182, 32, GOLD)
		_line("Completed: %d" % completed, 60, 306, 36, WHITE)
		_line(current, 60, 365, 25, MUTED, 850)
		return
	var t = result
	var ok = t.tests > 0 and t.tests == t.passing_tests and t.failing == 0 and t.errors == 0 and t.risky + t.pending == 0
	var status = "All tests passed!" if ok else "Run incomplete"
	if t.failing_tests or t.failing or t.errors:
		status = "Tests failed"
	_line(status, 60, 181, 32, GREEN if ok else RED)
	if details:
		_line("Non-passing tests", 60, 226, 27, GOLD)
		for i in range(page * 10, mini(names.size(), page * 10 + 10)):
			_line(names[i], 60, 258 + 26 * (i % 10), 23, RED, 805)
		if names.is_empty():
			_line("None", 60, 269, 26, GREEN)
		_line("Page %d / %d    [Left / Right]" % [page+1,maxi(1,ceili(names.size()/10.0))], 60, 543, 20, MUTED)
	else:
		_line("Totals", 60, 238, 31, GOLD)
		var rows = [["Scripts",t.scripts],["Tests",t.tests],["Passing tests",t.passing_tests],["Failing tests",t.failing_tests],["Passing asserts",t.passing],["Failing asserts",t.failing],["Pending / risky",t.pending + t.risky]]
		for i in rows.size():
			var color = WHITE
			if i in [2,4]: color = GREEN
			if i in [3,5,6] and rows[i][1]: color = RED
			_line(rows[i][0]+":", 60, 277+i*34, 28, WHITE)
			_line(rows[i][1], 350, 277+i*34, 28, color, 90, HORIZONTAL_ALIGNMENT_RIGHT)
		_line("Time       %.3f s" % duration, 600, 277, 23, WHITE)
		_line("Errors     %d" % t.errors, 600, 316, 23, RED if t.errors else MUTED)
		_line("Orphans    %d" % t.orphans, 600, 355, 23, GOLD if t.orphans else MUTED)
		_line("%d passed" % t.passing_tests, 60, 540, 30, GREEN)
		_line("%d failed" % t.failing_tests, 272, 540, 30, RED if t.failing_tests else GREEN)
		_line("Tests finished.", 470, 540, 30, WHITE)
	_line("[R] Run again     [Space] " + ("Summary" if details else "Details"), 60, 581, 20, MUTED)

