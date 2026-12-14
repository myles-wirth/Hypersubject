extends VSplitContainer

var control

var object
var ontology
var image
var label_name
var label_condition
var label_parents
var button_inspire
var button_artifact
var button_tracking

var counter : float = 0

var ont_select = -1

var update_interval = 2

var img_baby = preload("res://sprites/meeple_baby_0000.png")
var img_adult = preload("res://sprites/meeple_0000.png")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	control = $"../../.."
	ontology = $CenterContainer2/ColorRect
	image = $CenterContainer/TextureRect
	label_name = $LabelName
	label_condition = $LabelCondition
	label_parents = $LabelParents
	button_tracking = $ToggleTracking
	
func _process(delta: float) -> void:
	counter += delta
	if counter > update_interval:
		update_menu()
	#
	#var sine_wave = (sin(5*counter)/2)
	#sync_ontology()	
	#if ont_select != -1:
		#var target_ont = ontology.get_child(ont_select-1)
		#target_ont.self_modulate.v += sine_wave
		#button_inspire.set_visible(true)
		#button_artifact.set_visible(true)
	#else:
		#button_inspire.set_visible(false)
		#button_artifact.set_visible(false)
#
func update_menu():
	if object != null:
		var condition = object.condition
		label_condition.text = ("Condition: " + str(condition))
		ontology.color = object.ontology.get_child(0).color

func _on_button_destroy_pressed() -> void:
	object.queue_free()
