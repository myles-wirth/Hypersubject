extends VSplitContainer

var object
var ontology
var image
var label_name
var label_age

var counter : float = 0
var button_tracking
var ont_select = -1

var update_interval = 2

var img_baby = preload("res://sprites/meeple_baby_0000.png")
var img_adult = preload("res://sprites/meeple_0000.png")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ontology = $CenterContainer2/ontology
	image = $CenterContainer/TextureRect
	label_name = $LabelName
	label_age = $LabelAge
	button_tracking = $ToggleTracking
	
func _process(delta: float) -> void:
	counter += delta
	var sine_wave = (sin(10*counter)/10)+1
	if counter > update_interval:
		update_menu()
	
	if ont_select != -1:
		var target_ont = ontology.get_child(ont_select-1)
		target_ont.modulate.v = sine_wave
		
	if object != null:
		for i in 9:
				var col = object.ontology.get_child(i).color
				var outline = col
				if object.ont_lock[i] == true:
					outline = Color.WHITE
				if object.imaginary[i] != null:
					outline = object.imaginary[i]
				ontology.get_child(i).color = outline
				ontology.get_child(i).get_child(0).color = col
	
func update_menu():
	if object != null:
		var age = object.age
		
		if age < 16:
			image.texture = img_baby
		else:
			image.texture = img_adult
		label_name.text = str(object.selfname)
		label_age.text = ("Age: " + str(age))
		button_tracking.button_pressed = object.is_tracked
		
		
			
			



func _on_select_ont_1_pressed() -> void:
	ont_select = 1
