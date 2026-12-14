extends Node2D
class_name Place
var class_name_str = "Place"

#hookup
var place_polygon : Polygon2D
var scan_area : ShapeCast2D
var audio : AudioStreamPlayer

#shape
var vect1 := Vector2(0,0)
var vect2 := Vector2(100,0)
var vect3 := Vector2(100,100)
var vect4 := Vector2(0,100)
var ont_drift := 1
var vert_array = []

var focus : bool = false
var is_tracked : bool = false

var true_color
var place_sounds = [ 
	preload("res://sound/wind1.mp3"),
	preload("res://sound/wind2.mp3"),
	preload("res://sound/wind3.mp3"),
	preload("res://sound/wind4.mp3"),
	preload("res://sound/wind5.mp3"),
	preload("res://sound/water1.mp3"),
	preload("res://sound/water2.mp3"),
	preload("res://sound/water3.mp3"),
	preload("res://sound/water4.mp3"),
	preload("res://sound/loon1.mp3"),
	preload("res://sound/loon2.mp3"),
	preload("res://sound/frog1.mp3"),
	preload("res://sound/frog2.mp3"),
	preload("res://sound/frog3.mp3"),
	preload("res://sound/frog4.mp3"),
	preload("res://sound/birds1.mp3"),
	preload("res://sound/birds2.mp3"),
	preload("res://sound/birds3.mp3"),
	preload("res://sound/birds4.mp3"),
	preload("res://sound/birds5.mp3"),
	preload("res://sound/birds6.mp3"),
	preload("res://sound/birds7.mp3")
	]
var industrial_sounds = [
	preload("res://sound/industrial1.mp3"),
	preload("res://sound/industrial2.mp3"),
	preload("res://sound/industrial3.mp3"),
	preload("res://sound/industrial4.mp3"),
	preload("res://sound/industrial5.mp3"),
	preload("res://sound/industrial6.mp3"),
	preload("res://sound/industrial7.mp3"),
	preload("res://sound/industrial8.mp3"),
	preload("res://sound/industrial9.mp3"),
	preload("res://sound/industrial10.mp3"),
	preload("res://sound/industrial11.mp3")
]
#state
enum State {Dormant,Active}
var current_state = 0
var next_state = 0
var prev_state = 0
var counter : float = 0
var sleep_timer = 6
var comm_started = false
var cooldown = 3

#communication
var bodies_array
var comm_partner
var third_space
var noise = 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	audio = $AudioStreamPlayer
	place_polygon = get_node("ontology")
	scan_area = get_node("ScanArea")
	initialize_place()
	place_polygon.color = true_color
	var convex_shape = ConvexPolygonShape2D.new()
	convex_shape.points = place_polygon.polygon
	scan_area.shape = convex_shape
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if next_state != -1:
		current_state = prev_state
		current_state = next_state
		next_state = -1
		pass

	match current_state:
		State.Dormant:
			place_polygon.color = place_polygon.color.lerp(true_color,.0001)
			counter += delta
			if counter > sleep_timer:
				counter = 0
				bodies_array = scan_for_bodies()
				if bodies_array.size() > 0:
					next_state = State.Active
					if place_polygon.color.g > place_polygon.color.r:
						audio.play_random_audio(place_sounds)
					if place_polygon.color.g < place_polygon.color.r:
						audio.play_random_audio(industrial_sounds)
					
					#print("active (detected ", bodies_array.size(), ")")
		State.Active:
			if bodies_array.size() > 0:
				comm_partner = bodies_array[0]
				if comm_started != true:
					#print("[",bodies_array.size(),"]")
					if is_instance_valid(comm_partner) == true and comm_partner.is_communicating != true:
						comm_partner.comm_partner = self
						request_third_space.emit(self, comm_partner)
						#print("starting comm with human ", comm_partner.selfname)
						comm_started = true
						counter = 0
					#else: 
						#print("human ", comm_partner.selfname, " is unavailable")
					bodies_array.pop_front()
				else: 
					counter += delta
					if counter > cooldown:
						comm_started = false
						counter = 0
			else:
				#print("all partners checked")
				bodies_array = null
				comm_partner = null
				next_state = State.Dormant

signal request_third_space(self_id, comm_partner)
#
#func input_event():
	#print("input event")

func scan_for_bodies():
	var output = []
	scan_area.set_enabled(true)
	scan_area.force_shapecast_update()
	if scan_area.get_collision_count() > 0:
		for i in scan_area.get_collision_count():
				output.append(scan_area.get_collider(i).get_parent())
	scan_area.set_enabled(false)
	return output

func initialize_place() -> void:
	place_polygon.set_polygon(vert_array)
	place_polygon.set_color(true_color)
	get_node("./Area2D/CollisionPolygon2D").set_polygon(vert_array)
	pass
