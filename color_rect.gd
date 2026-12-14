extends ColorRect

var counter = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	counter += delta
	var sin = sin(counter)/20
	
	scale = Vector2(1+sin,1+sin)
