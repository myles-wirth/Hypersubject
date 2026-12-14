extends VSplitContainer

var object
var ontology
var image
var label_name
var label_age
var label_parents
var label_tip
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
	ontology = $CenterContainer2/ontology
	image = $CenterContainer/TextureRect
	label_name = $LabelName
	label_age = $LabelAge
	label_parents = $LabelParents
	button_tracking = $ToggleTracking
	button_inspire = $ButtonInspire
	button_artifact = $ButtonArtifact
	label_tip = $LabelTip
	
func _process(delta: float) -> void:
	counter += delta
	if counter > update_interval:
		update_menu()
	
	var sine_wave = (sin(5*counter)/2)
	sync_ontology()	
	if ont_select != -1:
		var target_ont = ontology.get_child(ont_select-1)
		target_ont.self_modulate.v += sine_wave
		button_inspire.set_visible(true)
		button_artifact.set_visible(true)
		label_tip.set_visible(false)
	else:
		button_inspire.set_visible(false)
		button_artifact.set_visible(false)
		label_tip.set_visible(true)

func update_menu():
	if object != null:
		var age = object.age
		
		if age < 16:
			image.texture = img_baby
		else:
			image.texture = img_adult
		label_name.text = str(object.selfname)
		label_age.text = ("Age: " + str(age))
		if object.parent1 != null and object.parent2 != null:
			label_parents.set_visible(true)
			label_parents.text = ("child of "  + str(object.parent1) + " and " + str(object.parent2))
		else: label_parents.set_visible(false)
		button_tracking.button_pressed = object.is_tracked
		
func sync_ontology():
	if object != null:
		for i in 9:
				var col = object.ontology.get_child(i).color
				var outline = col
				if object.ont_lock[i] == true:
					outline = Color.WHITE
				if object.imaginary[i] != null:
					outline = object.imaginary[i]
				ontology.get_child(i).color = outline
				ontology.get_child(i).self_modulate = Color.WHITE
				ontology.get_child(i).get_child(0).color = col

func _on_button_inscribe_pressed() -> void:
	object.imaginary[ont_select-1] = Color.RED
	ont_select = -1

func _on_button_artifact_pressed() -> void:
	object.force_artifact(ont_select-1)
	ont_select = -1

func _on_select_ont_1_pressed() -> void:
	ont_select = 1
	print(ont_select)

func _on_select_ont_2_pressed() -> void:
	ont_select = 2

func _on_select_ont_3_pressed() -> void:
	ont_select = 3

func _on_select_ont_4_pressed() -> void:
	ont_select = 4

func _on_select_ont_5_pressed() -> void:
	ont_select = 5

func _on_select_ont_6_pressed() -> void:
	ont_select = 6

func _on_select_ont_7_pressed() -> void:
	ont_select = 7

func _on_select_ont_8_pressed() -> void:
	ont_select = 8

func _on_select_ont_9_pressed() -> void:
	ont_select = 9
