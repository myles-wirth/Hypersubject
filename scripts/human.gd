extends Node2D
class_name Human
var class_name_str = "Human"

#names
var selfname : String
var parent1 = null
var parent2 = null

#hookup
var scan_area
var personal_space
var audio

#visuals
var sprite
var sprite_frame
@export var spr_scale := .1
var facing := 1
var spr_child = preload("res://sprites/human_child.tres")
var spr_adult = preload("res://sprites/human_adult.tres")
#sound
var human_sounds = [ preload("res://sound/xylo1.mp3"), preload("res://sound/xylo2.mp3"), preload("res://sound/xylo3.mp3"), preload("res://sound/xylo4.mp3"), preload("res://sound/xylo5.mp3"), preload("res://sound/xylo6.mp3"), preload("res://sound/xylo7.mp3"), preload("res://sound/xylo8.mp3"), preload("res://sound/xylo9.mp3") ]
var inscription_sounds = [preload("res://sound/inscribe1.mp3"),preload("res://sound/inscribe2.mp3")]
var is_tracked : bool = false
var track_locked = false
var focus : bool = false

#movement
@export var speed : float = 1
@export var distance := 0
var dist_travelled := 0
var direction : Vector2
@export var move_min : int = 30
@export var move_max : int = 50 #(+move_min)

#state
enum State {Update, Idle, Wander, Approach, Communicate, Death}
var state_str = ["Update", "Idle", "Wander", "Approach", "Communicate", "Death"]
var state_counter = randi_range(0,50)
var state_timeout = 2
var current_state = State.Idle
var prev_state = -1;
var next_state = -1;
var failsafe = 0

#communication
var is_communicating : bool = false
var comm_counter : float = 0
var comm_cooldown : float = 5
var comm_partner
var noise = 200
var third_space = null

#ontology
var ontology
@export var idea_chance = .01
var imaginary = [null,null,null,null,null,null,null,null,null]
var ont_lock = [false,false,false,false,false,false,false,false,false]
@export var creativity = .001
var abstract_colors = [ Color.RED, Color.ORANGE, Color.YELLOW, Color.PURPLE, Color.TEAL, Color.HOT_PINK]
var capture = 0

#lifetime
var age : int = 0
var age_counter = 0
var year_length = 10
var is_baby : bool = false
var child_chance = 20
var child_cap = 3
var death_chance = -50
var artifact_chance = 2
var capture_counter = 0
var capture_check_interval = 2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#hookup
	scan_area = find_child("ScanArea")
	personal_space = find_child("PersonalSpace")
	sprite = find_child("AnimatedSprite2D")
	sprite_frame = sprite.find_child("AnimatedSprite2D")
	audio = find_child("AudioStreamPlayer")
	ontology = find_child("ontology")
	ontology.visible = false
	build_ontology(ontology)

func _process(delta: float) -> void:
	#if is_communicating: sprite.set_modulate(Color.RED)
	#else: sprite.set_modulate(Color.WHITE)
	ontology.position = Vector2(0,-86) + (3 * Vector2(0, sin(state_counter)))
	capture_counter += delta
	if capture_counter > capture_check_interval:
		capture_counter = 0
		capture_check()
	
	
	#counter updates
	state_counter += delta
	age_counter += delta
	if is_communicating != true: comm_counter += delta
	
	if comm_partner != null and comm_partner is Place and is_communicating == false:
		next_state = State.Communicate
	
	if age_counter > year_length:
		birthday()
		age_counter = 0
	
	#visual updates
	sprite.scale.x = facing*spr_scale
	z_index = clamp(1 + position.y,1,3999)
	
	if is_tracked:
		ontology.modulate.a = 1
	else: ontology.modulate.a = .9
	
	if third_space == null:
		if is_tracked or focus:
			ontology.set_visible(true)
		else: ontology.set_visible(false)
	
	#if comm_partner:
		#if comm_partner.is_tracked or comm_partner.focus:
			#ontology.set_visible(true)

	prev_state = current_state
	
	if next_state != -1:
		#print(selfname, " goes from ", state_str[current_state], " to ", state_str[next_state])
		pass

	#state transitions
	match next_state:
		State.Update:
			current_state = State.Update
			is_communicating = false
			state_counter = 0
			state_timeout = randi() % 5
			dist_travelled = 0
			
		State.Idle:
			current_state = State.Idle
			sprite.play("idle")

		State.Wander:
			current_state = State.Wander
			sprite.play("walk")

		State.Approach:
			current_state = State.Approach
			is_communicating = true
			personal_space.set_enabled(true)
			sprite.play("walk")
		
		State.Communicate:
			current_state = State.Communicate
			is_communicating = true
			if third_space == null and is_instance_valid(comm_partner) == true:
				request_third_space.emit(self, comm_partner)
			if comm_partner is Human:
				sprite.play("walk")
				audio.play_random_audio(human_sounds)
			else:
				sprite.play("idle")

		State.Death:
			current_state = State.Death
			is_communicating = true
			sprite.play("idle")
	next_state = -1

	#state-based behavior
	match current_state:
		State.Update:
			next_state = State.Idle
			new_idea(idea_chance)
			if comm_counter > comm_cooldown:
				var scan = scan_for_nearest_human_or_artifact()
				if scan != null: 
					var comm_target = scan
					if comm_target.is_communicating == false and comm_target != self:
						comm_partner = comm_target
						approach_partner.emit(comm_target,self)
						next_state = State.Approach
						pass
			if next_state != State.Approach:
				if prev_state == State.Idle:
					var viable_destination = false
					while viable_destination == false:
						failsafe += 1
						if failsafe > 20:
							current_state = State.Death
							break
						direction = random_direction.call()
						distance  = randi() % move_min + move_max
						var new_dest = position + (distance*direction)
						var dest_check = RayCast2D.new()
						viable_destination = check_destination(new_dest,dest_check)
						if viable_destination == true:
							if dest_check.position.x < position.x:
								facing = -1
							else: facing = 1 
							sprite.scale.x = facing*spr_scale
						dest_check.free()
					next_state = State.Wander
					failsafe = 0
					pass
				
		State.Idle:
			imagine()
			if state_counter > state_timeout:
				next_state = State.Update
			pass

		State.Wander:
			imagine()
			position += speed*direction
			dist_travelled += speed
			if state_counter > state_timeout:
				next_state = State.Update
			if dist_travelled >= distance:
				next_state = State.Update
			pass
			
		State.Approach:
			if is_instance_valid(comm_partner) == false:
				personal_space.set_enabled(false)
				end_communication()
				#print("Communication Aborted ", third_space, comm_partner)
			else:
				direction = position.direction_to(comm_partner.position)
				position += speed*direction
				for i in personal_space.get_collision_count():
					if personal_space.get_collider(i).get_owner() == comm_partner:
						next_state = State.Communicate

		State.Communicate:
			if third_space == null or is_instance_valid(comm_partner) == false:
				end_communication()
				next_state = State.Update
			
		State.Death:
			next_state = State.Death
			if third_space != null:
				print("communicaiton ended due to death of ", self)
				third_space.queue_free()
			else:
				sprite.modulate += modulate.lerp(Color(.005,.005,.005,-.01), .995)
				if sprite.modulate.a <= 0: 
					death.emit(self)
					queue_free()
		
func random_direction():
		var move_x = randi_range(-10,10)
		var move_y = randi_range(-10,10)
		var dir = Vector2(move_x,move_y).normalized()
		return dir

signal request_third_space(self_id, comm_partner)

func end_communication():
	third_space = null;
	comm_partner = null;
	is_communicating = false
	comm_counter = 0
	pass

func check_destination(new_dest,RayCast):
	var dest_check = RayCast
	dest_check.position = new_dest
	add_sibling(dest_check)
	dest_check.target_position = Vector2(0,0)
	dest_check.collide_with_areas = true
	dest_check.collide_with_bodies = true
	dest_check.hit_from_inside = true
	dest_check.force_raycast_update()
	return dest_check.is_colliding()

func random_ontology(ontology_node):
	for i in 9:
		var r :float = randi() & 255
		var g :float = randi() & 255
		var b :float = randi() & 255
		var color = Color(r/256,g/256,b/256,1)
		ontology_node.get_child(i).set_color(color)
	pass
	
func mono_ontology(ontology_node):
	for i in 9:
		var color = Color(1,0,0,1)
		ontology_node.get_child(i).set_color(color)
	pass

func build_ontology(ontology_node):
	for i in 9:
		var color = Color(1,1,1,0)
		ontology_node.get_child(i).set_color(color)
	pass

func build_ontology_from_color_array(ontology_node,array):
	for i in 9:
		var index = randi() % array.size()
		var color = array[index]
		ontology_node.get_child(i).set_color(color)
	pass
	
func scan_for_humans():
	var output = null
	scan_area.set_enabled(true)
	scan_area.force_shapecast_update()
	var hits = scan_area.get_collision_count()
	if hits > 1:
		for i in hits:
			var hit = scan_area.get_collider(i).get_owner()
			if hit is Human and hit != self:
				output = hit
	scan_area.set_enabled(false)
	return output
	
func scan_for_nearest_human_or_artifact():
	var output = null
	scan_area.set_enabled(true)
	scan_area.force_shapecast_update()
	if scan_area.get_collision_count() > 1:
		output = scan_area.get_collider(1).get_owner()
	scan_area.set_enabled(false)
	return output
	
func is_selected_object(selected_object):
	if selected_object == self:
		focus = true
		sprite_frame.set_visible(true)
		#ontology.set_visible(true)
	else: 
		focus = false
		sprite_frame.set_visible(false)
		#if !is_communicating:
			#ontology.set_visible(false)
	pass

signal approach_partner(target_id, emitter_id)

func is_approached(approached_target,initiator):
	if approached_target == self and self != initiator:
		comm_partner = initiator
		third_space = initiator.third_space
		next_state = State.Approach
	pass

signal have_baby(obj_id)

signal request_artifact(self_id,idea)

func adulthood():
	is_baby = false
	noise = 80
	sprite.sprite_frames = spr_adult
	sprite_frame.sprite_frames = spr_adult
	spr_scale = .1
	sprite.scale = Vector2(spr_scale,spr_scale)

func new_idea(chance):
	for i in imaginary.size():
		var idea_roll = randi() % 1000
		if idea_roll < chance:
			var target_index = randi() % 8
			var new_value = abstract_colors[randi() % abstract_colors.size()]
			imaginary[target_index] = new_value
			#print(selfname, " had new idea: ", new_value, " index ", target_index)
		
func imagine():
	for i in 9:
		if imaginary[i] != null:
			ontology.get_child(i).color = ontology.get_child(i).color.lerp(imaginary[i],creativity)
	pass

func force_artifact(index):
	var idea = ontology.get_child(index).color
	request_artifact.emit(self,idea)
	audio.play_random_audio(inscription_sounds)
	pass

func birthday():
	age += 1
	if age < 16:
		is_baby = true
		sprite.sprite_frames = spr_child
		sprite_frame.sprite_frames = spr_child
		spr_scale += .004
		sprite.scale = Vector2(spr_scale,spr_scale)
		artifact_chance = 0
	if age == 16:
		adulthood()
	if age >= 20 and age < 50:
		var partner = scan_for_humans()
		if partner != null:
			if partner is Human and partner.age >= 20:
				var child_roll = randi() % 100
				#print(child_roll,"/",child_chance)
				if child_roll < child_chance:
					have_baby.emit(self, partner)
					print("BABY")
	if age > 25:
		var artifact_check = randi() % 100
		if artifact_check < artifact_chance:
			var rand = randi() % 8
			var idea = ontology.get_child(rand).color
			if idea.a == 1:
				request_artifact.emit(self,idea)
				audio.play_random_audio(inscription_sounds)
				print("ARTIFACT")
			
	if age > 50:
		speed = speed * .95
		sprite.speed_scale = sprite.speed_scale * .95
		var death_roll = randi() % 100
		if death_roll < death_chance + age:
			if is_communicating == true:
				death_chance = 100
			else:
				next_state = State.Death

signal death(obj)

func capture_check():
	var total = ont_color_check()
	if total > capture:
		#print(selfname, " has ", total, " red squares")
		capture = total
		#is_tracked = true
	if total < capture:
		#print(selfname, " lost red squares")
		capture = total
		if total == 0 and track_locked == false: is_tracked = false

func ont_color_check():
	var count = 0
	for i in 9:
		var col = ontology.get_child(i).color
		if color_check(col) == true:
			count += 1
	return count

func color_check(color) -> bool:
	if color.r8 > 200 and color.g8 < 30 and color.b8 < 30:
		return true
	else: return false
