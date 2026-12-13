extends Node2D
class_name MoveModule

#entropic module

var speed := 1
var direction : Vector2
#var parent : Creature

func _ready():
	var parent = get_parent()
	var behavior = BehaviorLibrary
	
	direction = BehaviorLibrary.random_direction.call()
	
	parent.core.set("speed",1)
	parent.core.set("direction",direction)
	queue_free()
	
