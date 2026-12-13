extends AudioStreamPlayer

func play_random_audio(array):
	var index = randi() % array.size()
	set_stream(array[index])
	set_volume_db(-15)
	play()
