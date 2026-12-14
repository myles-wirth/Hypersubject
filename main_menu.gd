extends VSplitContainer

var scene
var label_pop
var label_artifacts

var counter = 0
var update_interval = 2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scene = get_node("/root/Scene")
	print(scene)
	label_pop = $LabelPop
	label_artifacts = $LabelArtifacts

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	counter += delta
	if counter > update_interval:
		update_menu()
	pass
	
func update_menu():
	label_pop.text = "Population: " + str(scene.get_pop())
	label_artifacts.text = "Artifacts: " + str(scene.get_artifact_count())
