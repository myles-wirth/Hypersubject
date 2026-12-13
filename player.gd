extends Node

var humans
var places
var artifacts

var player_color = Color.RED
var influence = 0

var focus_object
var tracking_array = []
var track_all : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	capture_tally()
	pass

#func update_reach:
	#for i in humans.get_child_count():
		#var reach = false
		#for j in 8:
			#reach = match_ontology(player_color)

func toggle_track_all():
	track_all = !track_all
	for i in humans.get_child_count():
		humans.get_child(i).is_tracked = track_all
	for i in artifacts.get_child_count():
		artifacts.get_child(i).is_tracked = track_all

func _on_button_track_all_pressed() -> void:
	toggle_track_all()

func _on_toggle_tracking_toggled(toggled_on: bool) -> void:
	if focus_object != null: focus_object.is_tracked = toggled_on
	
func capture_tally():
	var total = 0
	var capture_list = []
	for i in humans.get_child_count():
		var tally = 0
		tally = humans.get_child(i).capture
		if tally > 0:
			capture_list.append(humans.get_child(i))
	for i in artifacts.get_child_count():
		var tally = 0
		tally = artifacts.get_child(i).capture
		if tally > 0:
			capture_list.append(artifacts.get_child(i))
		total += artifacts.get_child(i).capture
	for i in places.get_child_count():
		pass
	print(total, " influence")
	print(capture_list.size(), " objects captured")
	print(capture_list)
	
#func tether():
	#for i in 
		
