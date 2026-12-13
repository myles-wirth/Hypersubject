extends Area2D
class_name HitboxModule
var health_module : HealthModule

#persistent module

func _ready() -> void:
	var parent = get_parent()
	var health_module = parent.get_node_or_null("health")

#when damaged, pass attack details to the attached health_module
func damage(attack: Attack):
	var parent = get_parent()
	if health_module:
		health_module.damage(attack)
	parent.core.speed = attack.knockback_force
