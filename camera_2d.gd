extends Camera2D
@export var camera_speed = 1
@export var zoom_speed = Vector2(.03,.03)
var screen_width
var screen_height
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_width = get_viewport().get_visible_rect().size.x
	screen_height = get_viewport().get_visible_rect().size.y
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	limit_right = get_parent().world_width_px+(screen_width/4)
	limit_bottom = get_parent().world_height_px+(screen_width/4)
	limit_left = -(screen_width/4)
	limit_top = -(screen_height/4)
	if Input.is_action_pressed("CameraLeft") and global_position.x > limit_left + (screen_width/4):
		global_position.x -= camera_speed
	if Input.is_action_pressed("CameraRight") and global_position.x < limit_right + (screen_width/4):
		global_position.x += camera_speed
	if Input.is_action_pressed("CameraUp") and global_position.y > limit_top + (screen_height/4):
		global_position.y -= camera_speed
	if Input.is_action_pressed("CameraDown") and global_position.y < limit_bottom + (screen_height/4):
		global_position.y += camera_speed	
	if Input.is_action_just_released("ZoomIn") or Input.is_action_pressed("ZoomIn"):
		self.zoom += zoom_speed
	if Input.is_action_just_released("ZoomOut") or Input.is_action_pressed("ZoomOut"):
		self.zoom -= zoom_speed
	pass
