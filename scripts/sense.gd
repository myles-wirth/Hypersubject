extends Area2D
class_name SenseModule

#persistent module

@export var sense_range := 2
@export var sense_increment := 1
var senst_dist : float

func UpdateSenseRange():
	var sense_dist = sense_range*sense_increment
	var transform = Vector2(sense_dist,sense_dist)
	self.scale = transform
