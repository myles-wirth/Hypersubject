extends Node2D
class_name Artifact
var class_name_str = "Artifact"
var selfname

#hookup
var control
#var scan_area
var personal_space
#var audio

#visuals
var sprite
var sprite_frame
@export var spr_scale := .1
var focus : bool = false
var is_tracked : bool = false
#var facing := 1

#sound
#var human_sounds = [ preload("res://sound/wood1.mp3"), preload("res://sound/wood2.mp3") ]
#var sound_index = 0

#movement
#@export var speed : float = 1
#@export var distance := 0
#var dist_travelled := 0
#var direction : Vector2
#@export var move_min : int = 30
#@export var move_max : int = 50 #(+move_min)


#state
enum State {Update, Idle, Wander, Approach, Communicate, Death}
var state_str = ["Update", "Idle", "Wander", "Approach", "Communicate", "Death"]
var state_counter = randi_range(0,50)
var state_timeout = 2
var current_state = State.Idle
var prev_state = -1;
var next_state = -1;

#communication
var is_communicating : bool = false
var comm_counter : float = 0
var comm_cooldown : float = 5
var comm_partner
var noise = 5
var third_space = null

#ontology
var ontology
var capture = 0

#lifetime
var age_counter = 0
var condition = 100
var year_length = 10

var color

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#hookup
	#scan_area = find_child("ScanArea")
	personal_space = find_child("PersonalSpace")
	sprite = find_child("Sprite2D")
	sprite_frame = sprite.find_child("Sprite2D")
	sprite_frame.texture = sprite.texture
	z_index = clamp(1 + position.y,1,3999)

	#audio = find_child("AudioStreamPlayer")
	ontology = get_node("ontology")
	ontology.visible = false
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	ontology.position = Vector2(0,-86) + (3 * Vector2(0, sin(state_counter)))

	#counter updates
	#state_counter += delta
	age_counter += delta
	if age_counter > year_length:
		birthday()
		age_counter = 0

	if is_tracked:
		ontology.modulate.a = 1
	else: ontology.modulate.a = .9
	
	if third_space == null:
		if is_tracked or focus:
			ontology.set_visible(true)
		else: ontology.set_visible(false)

func color_check(color) -> bool:
	if color.r8 > 200 and color.g8 < 30 and color.b8 < 30:
		return true
	else: return false
	#
	##visual updates
	#
#
	#prev_state = current_state
	#
	#if next_state != -1:
		##print(selfname, " goes from ", state_str[current_state], " to ", state_str[next_state])
		#pass
#
	##state transitions
	#match next_state:
		#State.Update:
			#current_state = State.Update
			#is_communicating = false
			#state_counter = 0
			#state_timeout = randi() % 5
			#dist_travelled = 0
			#
		#State.Idle:
			#current_state = State.Idle
			#sprite.play("idle")
#
		#State.Wander:
			#current_state = State.Wander
			#sprite.play("walk")
#
		#State.Approach:
			#current_state = State.Approach
			#is_communicating = true
			#personal_space.set_enabled(true)
			#sprite.play("walk")
		#
		#State.Communicate:
			#current_state = State.Communicate
			#is_communicating = true
			#if third_space == null and is_instance_valid(comm_partner) == true:
				#request_third_space.emit(self, comm_partner)
			#sound_index = randi() % 2
			#audio.set_stream(human_sounds[sound_index])
			#audio.play()
			#if comm_partner is Human:
				#sprite.play("walk")
			#else:
				#sprite.play("idle")
#
		#State.Death:
			#current_state = State.Death
			#is_communicating = true
			#sprite.play("idle")
	#next_state = -1
	#sprite.modulate = Color.WHITE
	##state-based behavior
	#match current_state:
		#State.Update:
			#next_state = State.Idle
			#if comm_counter > comm_cooldown:
				#var scan = scan_for_humans(scan_area)
				#if scan != null: 
					#var comm_target = scan.get_parent()
					#if comm_target.is_communicating == false and comm_target != self:
						#comm_partner = comm_target
						#approach_partner.emit(comm_target,self)
						#next_state = State.Approach
						#pass
			#if next_state != State.Approach:
				#if prev_state == State.Idle:
					#var viable_destination = false
					#while viable_destination == false:
						#direction = random_direction.call()
						#distance  = randi() % move_min + move_max
						#var new_dest = position + (distance*direction)
						#var dest_check = RayCast2D.new()
						#viable_destination = check_destination(new_dest,dest_check)
						#if viable_destination == true:
							#if dest_check.position.x < position.x:
								#facing = -1
							#else: facing = 1 
							#sprite.scale.x = facing*spr_scale
						#dest_check.free()
					#next_state = State.Wander
					#pass
				#
		#State.Idle:
			#if state_counter > state_timeout:
				#next_state = State.Update
			#pass
#
		#State.Wander:
			#position += speed*direction
			#dist_travelled += speed
			#if state_counter > state_timeout:
				#next_state = State.Update
			#if dist_travelled >= distance:
				#next_state = State.Update
			#pass
			#
		#State.Approach:
			#if is_instance_valid(comm_partner) == false:
				#personal_space.set_enabled(false)
				#end_communication()
				##print("Communication Aborted ", third_space, comm_partner)
			#else:
				#direction = position.direction_to(comm_partner.position)
				#position += speed*direction
				#for i in personal_space.get_collision_count():
					#if personal_space.get_collider(i).get_owner() == comm_partner:
						#next_state = State.Communicate
		#State.Communicate:
			#if comm_partner is Place:
				#sprite.modulate = Color.RED
			#if third_space == null or is_instance_valid(comm_partner) == false:
				#end_communication()
				#next_state = State.Update
			#
		#State.Death:
			#if third_space != null:
				#print("communicaiton ended due to death of ", self)
				#third_space.queue_free()
			#sprite.modulate += modulate.lerp(Color(.005,.005,.005,-.01), .995)
			#if sprite.modulate.a <= 0: queue_free()
#
	#pass
	#
#func random_direction():
		#var move_x = randi_range(-10,10)
		#var move_y = randi_range(-10,10)
		#var dir = Vector2(move_x,move_y).normalized()
		#return dir
#
#signal request_third_space(self_id, comm_partner)
#
#func end_communication():
	#third_space = null;
	#comm_partner = null;
	#is_communicating = false
	#comm_counter = 0
	#pass
#
func build_ontology(color):
	ontology.find_child("ont").set_color(color)
	if color_check(color):
		capture = 1
	pass

#func scan_for_humans(scan_area):
	#var output = null
	#scan_area.set_enabled(true)
	#scan_area.force_shapecast_update()
	#if scan_area.get_collision_count() > 1:
		#output = scan_area.get_collider(1)
	#scan_area.set_enabled(false)
	#return output
	#
func is_selected_object(selected_object):
	if selected_object == self:
		sprite_frame.set_visible(true)
		ontology.set_visible(true)
		focus = true
	else: 
		sprite_frame.set_visible(false)
		if !is_communicating:
			ontology.set_visible(false)
		focus = false
	pass
#
	

#signal approach_partner(target_id, emitter_id)
#
#func is_approached(approached_target,initiator):
	#if approached_target == self and self != initiator:
		#comm_partner = initiator
		#third_space = initiator.third_space
		#next_state = State.Approach
	#pass

func birthday():
	condition -= 4
	if condition < 0:
		if third_space != null:
			third_space.queue_free()
		else:
			queue_free()
	#if age < 16:
		#is_baby = true
		#sprite.sprite_frames = spr_child
		#spr_scale += .004
		#sprite.scale = Vector2(spr_scale,spr_scale)
	#if age >= 16:
		#is_baby = false
		#noise = 80
		#sprite.sprite_frames = spr_adult
		#spr_scale = .1
		#sprite.scale = Vector2(spr_scale,spr_scale)
	#if age >= 20 and age < 50:
		#var partner = scan_for_humans(scan_area)
		#if partner != null:
			#if partner.get_parent().age >= 20:
				#var child_roll = randi() % 100
				#if child_roll < child_chance:
					#have_baby.emit(self)
					#print("BABY")
	#if age > 50:
		#speed = speed * .95
		#sprite.speed_scale = sprite.speed_scale * .95
		#var death_roll = randi() % 100
		#if death_roll < death_chance + age:
			#if is_communicating == true:
				#death_chance = 100
			#else:
				#print("DEATH")
				#next_state = State.Death
