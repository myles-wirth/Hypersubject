extends Node2D
class_name HungerModule

#entropic module

enum Diet { Herbivore, Carnivore, Omnivore }
@export var diet = Diet.Herbivore 
func _ready():
	var parent = get_parent()
	var behavior = BehaviorLibrary
	
	parent.mind.set("hunger",0)
	parent.core.set("diet", diet)
	queue_free()
