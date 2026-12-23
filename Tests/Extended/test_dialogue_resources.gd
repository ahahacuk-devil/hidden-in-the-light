extends GutTest

func test_voice_pitch_range():
	var line = DialogueText.new()
	assert_gt(line.text_volme_pitch_min, 0.0)
	assert_lt(line.text_volme_pitch_min, 1.0)
	assert_gt(line.text_volme_pitch_max, 1.0)

func test_portrait_rest_frame():
	var line = DialogueText.new()
	assert_gte(line.speaker_img_rest_frame, 0)
	assert_lt(line.speaker_img_rest_frame, line.speaker_img_Hframes)

func test_choice_portrait_frame():
	var choice = DialogueChoice.new()
	assert_gte(choice.speaker_img_select_frame, 0)
	assert_lt(choice.speaker_img_select_frame, choice.speaker_img_Hframes)

func test_choice_copy_preserves_action():
	var choice = DialogueChoice.new()
	var action = DialogueFunction.new()
	action.function_name = "open_door"
	action.target_path = NodePath("House/Door")
	action.function_arguments = [1, true]
	choice.choice_text.append("Открыть")
	choice.choice_function_call.append(action)
	var copy = choice.duplicate(true)
	assert_eq(copy.choice_text.size(), copy.choice_function_call.size())
	assert_eq(copy.choice_function_call[0].target_path, action.target_path)
	assert_eq(copy.choice_function_call[0].function_name, "open_door")
	assert_eq(copy.choice_function_call[0].function_arguments, [1, true])

func test_independent_choices():
	var first = DialogueChoice.new()
	var second = DialogueChoice.new()
	first.choice_text.append("Да")
	assert_eq(second.choice_text.size(), 0)

func test_text_copy_preserves_lines():
	var line = DialogueText.new()
	line.text = "Привет!\nКак дела?"
	line.speaker_name = "Мия"
	line.text_speed = 5.8
	var copy = line.duplicate()
	assert_eq(copy.text, line.text)
	assert_eq(copy.speaker_name, line.speaker_name)
	assert_eq(copy.text_speed, line.text_speed)

