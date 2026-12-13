extends Polygon2D
var camera
var target_position = global_position
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	camera = $"../../Camera2D"
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	target_position = camera.position + Vector2(200,200)
	global_position += (target_position - global_position)/100
	pass

func update_target_position(new_position):
#	target_position = new_position
	pass
