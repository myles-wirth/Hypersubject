extends Control

var player
var audio
var mouse_check : RayCast2D
var mouse_over_gui : bool = false

var human_sounds = [ preload("res://sound/wood1.mp3"), preload("res://sound/wood2.mp3") ]
var artifact_sounds = [ preload("res://sound/stone1.mp3"), preload("res://sound/stone2.mp3")]
var place_sounds = [ preload("res://sound/wind1.mp3"), preload("res://sound/water1.mp3")]
var destroy_sound = [ preload("res://sound/smash1.mp3") ]
var sound_index = 0
var next_sound = 0

enum Menu { main, human, artifact }
var menu_array
var menu_main
var menu_human
var menu_place
var menu_artifact
var focus_object
var current_menu

var ray

func _ready() -> void:
	#hookup
	player = $"../../player"
	mouse_check = $"../../MouseRay"
	audio = $AudioStreamPlayer
	menu_main = $MenuFrame/Margin/MainMenu
	menu_human = $MenuFrame/Margin/HumanMenu
	menu_artifact = $MenuFrame/Margin/ArtifactMenu
	menu_array = [ menu_main, menu_human, menu_artifact ]

func _process(_delta: float) -> void:
	if focus_object == null and current_menu != Menu.main:
		menu_change(menu_main)
		current_menu = Menu.main
	if Input.is_action_just_released("LeftClick") and !mouse_over_gui:
		var clicked_object = get_obj_at_mouse_pos(ray)
		if clicked_object != null and (clicked_object.get_owner() is Human or Place or Artifact):
			focus_object = clicked_object.get_owner()
			new_selection.emit(focus_object)
			if focus_object is Human:
				audio.play_random_audio(human_sounds)
				menu_change(menu_human)
				current_menu = Menu.human
				menu_human.object = focus_object
				menu_human.update_menu()
			if focus_object is Place:
				audio.play_random_audio(place_sounds)
			if focus_object is Artifact:
				audio.play_random_audio(artifact_sounds)
				menu_change(menu_artifact)
				current_menu = Menu.artifact
				menu_artifact.object = focus_object
				menu_artifact.update_menu()
		else: 
			focus_object = null

		menu_human.ont_select = -1
		player.focus_object = focus_object
		clicked_object = null
	if Input.is_action_just_released("RightClick"):
		new_selection.emit(null)
		player.focus_object = null
		menu_human.ont_select = -1
		menu_change(menu_main)
	
func menu_change(new_menu):
	for i in menu_array.size():
		var menu = menu_array[i]
		if menu != new_menu: 
			menu.set_visible(false)
		else:
			menu.set_visible(true)

signal new_selection(selected_obj)

func get_obj_at_mouse_pos(ray):
		var mouse_pos = mouse_check.get_global_mouse_position()
		mouse_check.set_position(mouse_pos)
		mouse_check.collide_with_areas = true
		mouse_check.collide_with_bodies = true
		mouse_check.hit_from_inside = true
		mouse_check.set_collision_mask_value(5,true)
		mouse_check.target_position = Vector2(0,10)
		mouse_check.force_raycast_update()
		mouse_check.set_position(Vector2(0,0))

		return mouse_check.get_collider()


func _on_button_destroy_pressed() -> void:
	audio.play_random_audio(destroy_sound)
