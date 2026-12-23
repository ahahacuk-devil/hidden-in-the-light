extends GutTest

func _scroll(path, direction):
	var layer = autofree(load(path).new())
	layer._process(0.25)
	layer._process(0.75)
	assert_eq(layer.scroll_offset, Vector2(100 * direction, 0))
	layer.speed = 0
	layer._process(1.0)
	assert_eq(layer.scroll_offset, Vector2(100 * direction, 0))

func test_bg_scroll():
	_scroll("res://bg/bg.gd", -1)

func test_parallax_layer_2_scroll():
	_scroll("res://bg/parallax_layer_2.gd", -1)

func test_parallax_layer_3_scroll():
	_scroll("res://bg/parallax_layer_3.gd", -1)

func test_parallax_layer_4_scroll():
	_scroll("res://bg/parallax_layer_4.gd", -1)

func test_parallax_layer_5_scroll():
	_scroll("res://bg/parallax_layer_5.gd", -1)

func test_parallax_layer_6_scroll():
	_scroll("res://bg/parallax_layer_6.gd", 1)

func test_bird_1_scroll():
	_scroll("res://bird/bird_1.gd", 1)

