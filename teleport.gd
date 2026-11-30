#extends Area2D
#
#@export var nextSceneName: String
#
#
#func _on_body_entered(body: Node2D) -> void:
	#var NextScene = load("res://scenes/" + nextSceneName + ".tscn")
	#print("сигнал получен")
	#get_tree().change_scene_to_packed(NextScene)

extends Area2D

@export_file("*.tscn") var next_scene_path: String = ""

var _is_teleporting: bool = false


func _on_body_entered(body: Node2D) -> void:
	if _is_teleporting or not _is_player(body):
		return
	_teleport()


func _is_player(body: Node2D) -> bool:
	return body != null and body.has_method("player")


func _teleport() -> void:
	if next_scene_path.is_empty() or not ResourceLoader.exists(next_scene_path):
		push_error("Сцена для телепорта не найдена: " + next_scene_path)
		return
	_is_teleporting = true
	get_tree().change_scene_to_file.call_deferred(next_scene_path)
