extends Node2D

var count : int = 0
var timeout : int = 100 
var obj1 : Object
var obj2 : Object
var message_sequence : Array
var line
var x_offset = randi_range(-30,30)
var visualize = false

func _ready() -> void:
	set_z_index((obj1.get_z_index()+obj2.get_z_index())/2)
	if obj1 is Place or obj2 is Place:
		@warning_ignore("narrowing_conversion")
		set_z_index(maxf(obj1.z_index,obj2.z_index)+1)
	
	line = Line2D.new()
	line.add_point(Vector2())
	line.add_point(Vector2())
	line.set_end_cap_mode(2)
	line.set_round_precision(100)
	line.set_width(8)
	add_child(line)
		
	message_sequence = speak(obj1, obj2)
	message_sequence.append_array(speak(obj2, obj1))
	message_sequence.shuffle()

func _process(_delta: float) -> void:
	if is_instance_valid(obj1) and is_instance_valid(obj2):
		if obj1.is_tracked or obj1.focus or obj2.is_tracked or obj2.focus:
			visualize = true
			
		if visualize:
			if message_sequence.size() > 0:
				if obj1 is Human or obj1 is Artifact:
					obj1.find_child("ontology").set_visible(true)
				if obj2 is Human or obj2 is Artifact:
					obj2.find_child("ontology").set_visible(true)
			
		else: visualize = false
		
		count += 1
		if count > 1000:
			queue_free()
		resolve_messages(message_sequence)
		if message_sequence.size() == 0:
			queue_free()
	else:
		queue_free()

#message format: [ value([r,g,b]), index(int), speaker class(parent object), listerner class(parent object)]
func speak(speaker, listener) -> Array:
	var message_array = []
	var noise = speaker.noise
	if listener is Artifact: noise = 200
	if speaker is Human:
		for i in 9:
			var value = speaker.ontology.get_child(i).color
			#some kind of gamestate check here for player unlocks
			var message_recieved = transmit(noise)
			if message_recieved == true and value.a >= 1:
				var index = i
				message_array.append([value, index, speaker, listener])
	if speaker is Place:
		var message_recieved = transmit(noise)
		if message_recieved == true:
			var value = speaker.find_child("ontology").color
			var index = randi() % 8
			message_array.append([value,index,speaker,listener])
	if speaker is Artifact:
		var message_recieved = transmit(noise)
		if message_recieved == true:
			var value = speaker.find_child("ontology").get_child(0).color
			var index = randi() % 8
			message_array.append([value,index,speaker,listener])
	return message_array
	
func resolve_messages(message_array : Array):
	if message_array.size() > 0:
		var message = message_array[0]
	
		var value = message[0]
		var index = message[1]
		var speaker = message[2]
		var listener = message[3]
		var speaker_polygon
		var listener_polygon
		var offset : float 
		var line_start
		var line_end
		var line_pos
		var transfer_rate
		
		offset = float(count)/100
		if speaker != null and listener != null:
			if speaker is Human:
				speaker_polygon = speaker.find_child("ontology").get_child(index)
				line_start = speaker_polygon.global_position
				
			if speaker is Place:
				speaker_polygon = speaker.find_child("ontology")
				line_start = listener.global_position + Vector2(x_offset,10)
				
			if speaker is Artifact:
				speaker_polygon = speaker.find_child("ontology").get_child(0)
				line_start = speaker_polygon.global_position

			if listener is Human:
				transfer_rate = .03
				if listener.ont_lock[index] == true: transfer_rate = 0
				listener.imaginary[index] = null
				listener_polygon = listener.find_child("ontology").get_child(index)
				line_end = listener_polygon.global_position
				
				#educating children
				listener_polygon.color.a = 1.0
				
				#vis effects
				listener_polygon.get_child(0).color.a = (1-(5*offset))

			if listener is Place:
				transfer_rate = .0012
				listener_polygon = listener.find_child("ontology")
				line_end = speaker.global_position + Vector2(x_offset,10)
				
			if listener is Artifact:
				transfer_rate = 0
				listener_polygon = listener.find_child("ontology").get_child(0)
				line_end = listener_polygon.global_position

			#color change
			listener_polygon.color = listener_polygon.color.lerp(value,transfer_rate)

			if visualize:
				line_pos = line_end + ((line_start-line_end)/count)
				line.set_point_position(0, line_start)
				line.set_point_position(1,line_pos)
				line.set_default_color(speaker_polygon.color + (Color(1,1,1,1)/count))
				line.set_modulate(Color(1,1,1,1-offset))
			if count > timeout:
				message_array.pop_front()
				x_offset = randi_range(-30,30)
				if message_array.size() == 0:
					end_communication()
				else:
					count = 0
		else: end_communication()
pass
	
func transmit(noise):
	var sig = randi() % 100
	if sig > noise:
		return true
	else: 
		return false

func end_communication():
	if visualize:
		if obj1 is Human or obj1 is Artifact:
			obj1.find_child("ontology").set_visible(false)
		if obj2 is Human or obj2 is Artifact:
			obj2.find_child("ontology").set_visible(false)
	queue_free()
