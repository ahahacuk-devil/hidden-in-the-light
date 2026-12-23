extends GutTest

var screen
var anim
func before_each():
	screen = preload("res://transition_screen.gd").new()
	anim = AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	var library = AnimationLibrary.new()
	for key in ["fade_to_black","fade_to_normal"]:
		library.add_animation(key, Animation.new())
	anim.add_animation_library("", library)
	screen.add_child(anim)
	add_child_autofree(screen)
	anim.animation_finished.connect(screen._on_AnimationPlayer_animation_finished)
	watch_signals(screen)

func test_begin_fade():
	screen.transition()
	assert_eq(anim.current_animation, "fade_to_black")
	assert_signal_not_emitted(screen, "transitioned")

func test_midpoint():
	screen.transition()
	anim.advance(0.5)
	assert_signal_not_emitted(screen, "transitioned")

func test_restore_after_black():
	screen.transition()
	anim.advance(1.1)
	assert_signal_emit_count(screen, "transitioned", 1)
	assert_eq(anim.current_animation, "fade_to_normal")

func test_restore_does_not_repeat_signal():
	screen.transition()
	anim.advance(1.1)
	anim.advance(1.1)
	assert_signal_emit_count(screen, "transitioned", 1)
	assert_false(anim.is_playing())

func test_ignore_other_animation():
	screen._on_AnimationPlayer_animation_finished("idle")
	assert_signal_not_emitted(screen, "transitioned")
	assert_false(anim.is_playing())

