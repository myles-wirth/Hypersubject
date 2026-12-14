extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var hyperobject = $"../../../../player/ont"
	#hyperobject_target_position.connect(hyperobject.update_target_position)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	hyperobject_target_position.emit(global_position)
	pass

signal hyperobject_target_position(pos)
