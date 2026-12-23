extends GutTest

var p
func before_each():
	p = add_child_autofree(preload("res://scene/player.tscn").instantiate())
	watch_signals(p)

func test_spawn_alive():
	assert_eq(p.health, 100)
	assert_true(p.is_physics_processing())

func test_zero_damage():
	p.take_damage(0)
	assert_eq(p.health, 100)
	assert_signal_not_emitted(p, "damaged")

func test_negative_damage_cannot_heal():
	p.take_damage(20)
	p.take_damage(-10)
	assert_eq(p.health, 80)
	assert_signal_emit_count(p, "damaged", 1)

func test_partial_hit():
	p.take_damage(25)
	assert_eq(p.health, 75)
	assert_signal_emitted_with_parameters(p, "damaged", [25])
	assert_signal_not_emitted(p, "defeated")

func test_last_health_point():
	p.take_damage(99)
	assert_eq(p.health, 1)
	assert_true(p.is_physics_processing())
	assert_signal_not_emitted(p, "defeated")

func test_accumulated_damage():
	p.take_damage(40)
	p.take_damage(60)
	assert_eq(p.health, 0)
	assert_signal_emit_count(p, "damaged", 2)
	assert_signal_emit_count(p, "defeated", 1)

func test_overkill_clamped():
	p.take_damage(350)
	assert_eq(p.health, 0)
	assert_signal_emit_count(p, "defeated", 1)

func test_ignore_hits_after_death():
	p.take_damage(100)
	p.take_damage(100)
	assert_signal_emit_count(p, "damaged", 1)
	assert_signal_emit_count(p, "defeated", 1)

func test_death_stops_motion():
	p.velocity = Vector2.RIGHT * 100
	p.sprite.play("right")
	p.take_damage(100)
	assert_eq(p.velocity, Vector2.ZERO)
	assert_false(p.is_physics_processing())
	assert_eq(p.sprite.animation, &"idle")

func test_health_is_per_player():
	var other = add_child_autofree(preload("res://scene/player.tscn").instantiate())
	p.take_damage(100)
	assert_eq(other.health, 100)
	assert_true(other.is_physics_processing())

