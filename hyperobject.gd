extends Polygon2D
var camera
var humans
var artifacts
var target_position = global_position
var capture_array = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	camera = $"../../Camera2D"
	humans = $"../../humans"
	artifacts = $"../../artifacts"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var view_width = get_viewport_rect().size.x
	var view_height = get_viewport_rect().size.y
	target_position = camera.position + Vector2(view_width/3,-view_height/3)
	global_position += (target_position - global_position)/100
	get_captured_objects()
	#draw_lines()
	pass

func get_captured_objects():
	for i in humans.get_child_count():
		var obj = humans.get_child(i)
		if obj.capture > 0:
			capture_array.append(obj)
		#print(capture_array)
			
func draw_lines():
	for i in capture_array.size():
		var line = Line2D.new()
		add_child(line)
		line.points = [ global_position, capture_array[i].global_position ]
		line.default_color = Color.RED
