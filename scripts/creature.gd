extends Node2D
class_name Creature

#state management
var state_counter = randi_range(0,50);
@export var current_state = State.Idle;
var prev_state = 0;
var next_state = 0;
@export var state_timeout = 35
enum State {Update, Idle, Wander, Hunt, Socialize}

#core stats
var edible = false
var sprite = Sprite2D
var direction : Vector2
@export var speed : float = 1
@export var attack_damage := 1
@export var knockback_force := 1
@export var hunger_rate := 1

var core = {}
var mind = {}
var behavior = BehaviorLibrary

var ontology = {}
var language = {}
var repertoire = {}

#capacities
var move
var sense
var body2D

###

func _ready() -> void:
	#initialize all possible modules
	#behavior = BehaviorLibrary
	sprite = get_node("AnimatedSprite2D")
	move = get_node_or_null("move")
	body2D = get_node("CharacterBody2D")
	if move:
		move = true
	sense = get_node_or_null("sense")
	pass # Replace with function body.


func _process(delta: float) -> void:
	state_counter += 1
	
	if next_state == State.Update:
		state_counter = 0
		prev_state = current_state
		current_state = State.Update
		next_state = -1
	
	match current_state:
		State.Update:
			mind.sort()
			if sense:
				sense.UpdateSenseRange()
			var mind_array = mind.keys()
			var drive = mind_array.front()
			
			if drive == "hunger":
				if sense:
					var food = behavior.locate_food(body2D, sense)
					if food:
						core.direction = global_position.direction_to(food.global_position)
						current_state = State.Wander
					else:
						core.direction = behavior.random_direction.call()
						current_state = State.Wander
			if drive == null:
				current_state = State.Idle
				if move:
					var wander_chance = randi_range(0,100)
					if wander_chance > 50:
						core.direction = behavior.random_direction.call()
						current_state = State.Wander
		
		State.Idle:
			sprite.play("default",1,0)
			if state_counter > state_timeout:
				next_state = State.Update
				#state_counter = 0

		State.Wander:
			if move:
				var velocity = behavior.move.call(core.speed,core.direction)
				position += velocity
				
			sprite.play("new_animation",1,0)
			if state_counter > state_timeout:
				next_state = State.Update
				#state_counter = 0

#func _state_timeout(state,counter,timeout):
	#if counter > timeout:
		#counter = 0
		#state = State.Update
	

func _on_hitbox_body_entered(area):
	if area is HitboxModule:
		var hitbox : HitboxModule = area
		
		var attack = Attack.new()
		attack.attack_damage = attack_damage
		attack.knockback_force = knockback_force
		hitbox.damage(attack)
