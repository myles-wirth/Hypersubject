extends Node
#class_name BehaviorLibrary

#func _ready():
	#Global.behavior = self
	
func random_direction():
		var move_x = randi_range(-1,1)
		var move_y = randi_range(-1,1)
		var dir = Vector2(move_x,move_y).normalized()
		return dir

func move(speed,direction):
	var output = direction*speed
	return output

func locate_food(body2D : CharacterBody2D, sense : SenseModule):
	var nearby_food = []
	var closest_food = null
	if sense.has_overlapping_bodies():
		var bodies = sense.get_overlapping_bodies()
		for body in bodies:
			if body.get_parent().edible:
				nearby_food.push_front(body)
	if nearby_food.size() > 0:
		var min_distance = INF	
		for body in nearby_food:
	   		 # Skip self
			if body != body2D:
				var dist = get_parent().position.distance_squared_to(body.get_parent().global_position)
				if dist < min_distance:
					min_distance = dist
					closest_food = body
	return closest_food


	
