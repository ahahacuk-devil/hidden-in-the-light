extends Node2D
@export var dialog_name: String = "RADIO_GIRL"
var _player_in_area: bool = false
func _process(_delta: float) -> void:    
	if _can_start_dialog():        
		Dialogic.start(dialog_name)
func _can_start_dialog() -> bool:   
	return _player_in_area and Input.is_action_just_pressed("dialog")
func _is_player(body: Node2D) -> bool:    
	return body != null and body.has_method("player")
func _on_sprite_2d_body_entered(body: Node2D) -> void:    
	if _is_player(body):        
		_player_in_area = true
func _on_sprite_2d_body_exited(body: Node2D) -> void:    
	if _is_player(body):        
		_player_in_area = false

#extends Node2D
#
#var player_in_area = false
#
#
#func _ready() -> void:
	#pass # Replace with function body.
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#if player_in_area:
		#if Input.is_action_just_pressed("dialog"):
			#Dialogic.start("RADIO_GIRL")
	#pass
#
#
#func _on_sprite_2d_body_entered(body: Node2D) -> void:
	#if body.has_method("player"):
		#player_in_area = true
	#pass # Replace with function body.
#
#
#func _on_sprite_2d_body_exited(body: Node2D) -> void:
	#if body.has_method("player"):
		#player_in_area = false
