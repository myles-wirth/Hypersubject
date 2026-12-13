extends Camera2D
@export var camera_speed = 1
@export var zoom_speed = Vector2(.03,.03)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#drag_vertical_enabled = true
	#drag_horizontal_enabled = true
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("CameraLeft"):
		self.position.x -= camera_speed
	if Input.is_action_pressed("CameraRight"):
		self.position.x += camera_speed
	if Input.is_action_pressed("CameraUp"):
		self.position.y -= camera_speed
	if Input.is_action_pressed("CameraDown"):
		self.position.y += camera_speed	
	#if Input.is_action_just_released("ZoomIn") or Input.is_action_pressed("ZoomIn"):
		#self.zoom += zoom_speed
	#if Input.is_action_just_released("ZoomOut") or Input.is_action_pressed("ZoomOut"):
		#self.zoom -= zoom_speed
	pass
