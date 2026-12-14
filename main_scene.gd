extends Node2D

var player
var control
var places
var humans
var artifacts

@export var world_width = 10
@export var world_height = 5
var world_width_px
var world_height_px
@export var place_size = 100
@export var human_count = 10
var humans_counter = 0
@export var population_cap = 50
var time_counter = 0

var world_colors = [Color.GREEN,Color.BLUE, Color.ORANGE, Color.YELLOW, Color.PURPLE, Color.HOT_PINK, Color.TEAL]



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	world_width_px = world_width*place_size 
	world_height_px = world_height*place_size 
	control = $CanvasLayer/Control
	player = $player
	places = $places
	humans = $humans
	artifacts = $artifacts
	
	player.humans = humans
	player.places = places
	player.artifacts = artifacts
	#button_track_all.track_all_toggle.connect(player.track_all)
	
	build_land(places)
	
	for i in (human_count):
		var new_human = create_human(humans,Vector2((world_width*place_size)*.5,(world_height*place_size)*.5))
		new_human.age = randi() % 50
		new_human.age_counter = randf_range(0,9)
		if new_human.age > 15:
			new_human.adulthood()
			new_human.build_ontology_from_color_array(new_human.ontology,world_colors)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func build_land(node):
	var rows = world_width + 1
	var columns = world_height + 1
	#var vert_count = (rows*columns)
	var vert_array = Array()
	var row_array = Array()
	var vect_x
	var vect_y
	var polygon_array
		
	#randomize vertices
	for _x in (rows):
		for _y in (columns):
			vect_x = (randi() % (place_size - 20)) + 10 + (place_size * _x)
			vect_y = (randi() % (place_size - 20)) + 10 + (place_size * _y)
			var vert = Vector2(vect_x,vect_y)
			row_array.append(vert)
		var dupe_row = row_array.duplicate()
		vert_array.append(dupe_row)
		row_array.clear()
	
	#create places, passing vertices from array 
	for _x in (world_width):
		for _y in (world_height):
			var vert1 = vert_array[_x][_y]
			var vert2 = vert_array[_x+1][_y]
			var vert3 = vert_array[_x+1][_y+1]
			var vert4 = vert_array[_x][_y+1]
			polygon_array = [ vert1, vert2, vert3, vert4 ]
			var new_place = preload("res://scenes/place.tscn").instantiate()
			new_place.request_third_space.connect(create_third_space)
			new_place.vert_array = polygon_array.duplicate()
			#new_place.find_child("Area2D").input_event.connect(control.object_clicked)
			
			var r = randf_range(0, .1)
			var g = randf_range(.35, 1)
			var b : = randf_range(.25, .4)
			var col = Color(r,g,b,1)
			new_place.true_color = col
			world_colors.append(col)

			node.add_child(new_place)
			new_place.set_name("place")
	
func create_human(parent_node, pos : Vector2):
	var new_human = preload("res://scenes/human.tscn").instantiate()
	new_human.position = pos
	new_human.selfname = generate_name()
	humans_counter += 1
	new_human.have_baby.connect(human_born)
	new_human.request_third_space.connect(create_third_space)
	new_human.request_artifact.connect(create_artifact)
	new_human.death.connect(human_dies)
	parent_node.add_child(new_human)
	control.new_selection.connect(new_human.is_selected_object)
	new_human.set_name("human")
	for i in (parent_node.get_child_count()):
		var human = parent_node.get_child(i)
		if human != new_human:
			new_human.approach_partner.connect(human.is_approached)
			human.approach_partner.connect(new_human.is_approached)
			pass
		pass
	return new_human

func create_artifact(creator,idea):
	var new_artifact = preload("res://scenes/artifact.tscn").instantiate()
	new_artifact.position = creator.position + Vector2(20 * creator.facing, 10)
	control.new_selection.connect(new_artifact.is_selected_object)
	artifacts.add_child(new_artifact)
	new_artifact.build_ontology(idea)
	new_artifact.set_name("artifact")
	pass

func human_born(parent_1,parent_2):
	var new_human = create_human(humans,parent_1.position)
	print(new_human.selfname, " was born to ", parent_1.selfname, " and ", parent_2.selfname)
	new_human.parent1 = parent_1.selfname
	new_human.parent2 = parent_2.selfname
	adjust_birthrate()
	
func adjust_birthrate():
	var pop = humans.get_child_count()
	var new_birthrate = (-4.16*pop + 104.16)
	for i in pop:
		humans.get_child(i).child_chance = new_birthrate
	print("birthrate set to ", new_birthrate )

func human_dies(obj):
	print(obj.selfname, " died")
	adjust_birthrate()

func create_third_space(obj1,obj2):
	var third_space = preload("res://scenes/thirdspace.tscn").instantiate()
	third_space.obj1 = obj1
	third_space.obj2 = obj2
	add_child(third_space)
	third_space.set_name("thirdspace")
	obj1.third_space = third_space
	obj2.third_space = third_space
	pass

func get_pop():
	return humans.get_child_count()
	
func get_artifact_count():
	return artifacts.get_child_count()

func generate_name():
	var consonants = ["", "b", "r", "l", "qu", "sh", "w", "t", "s", "p", "d", "g", "j", "k", "l", "z", "x", "ch", "v", "m", "n", "ch"]
	var vowels = [ "a", "e", "ee", "i", "o", "u", "y", "oo"]
	var end_vowel = ["", "", "", "", "", "", "", "", "", "", "a", "i", "o", "u", "y" ]
	var new_name = consonants.pick_random() + vowels.pick_random() + consonants.pick_random() + vowels.pick_random() + consonants.pick_random()
	new_name = new_name[0].to_upper() + new_name.substr(1)
	return new_name
