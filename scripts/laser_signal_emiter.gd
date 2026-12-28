extends Area2D

@export var emmitting := false: set = emmittingChanged

#Godot does not have set types for some reason. Why
var enteredBodies: Dictionary[int, WeakRef] = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	body_entered.connect(onBodyEntered)
	area_entered.connect(onBodyEntered)
	body_exited.connect(onBodyExited)
	area_exited.connect(onBodyExited)

func emmittingChanged(new_value: bool) -> void:
	if emmitting == new_value:
		return
	emmitting = new_value
	for key in enteredBodies.keys():
		var body = enteredBodies[key].get_ref()
		if body == null:
			enteredBodies.erase(key)
		elif emmitting == false:
			if body.has_method("_laser_exited"):
				body._laser_exited()
		else:
			if body.has_method("_laser_entered"):
				body._laser_entered()
	
func onBodyEntered(body: Node2D):
	if body.has_method("_laser_entered"):
		if emmitting:
			body._laser_entered()
		enteredBodies[body.get_instance_id()] = weakref(body)

func onBodyExited(body: Node2D):
	var tryGetValue = enteredBodies.get(body.get_instance_id())
	if tryGetValue != null && tryGetValue.get_ref() == body:
		if body.has_method("_laser_exited"):
			if emmitting:
				body._laser_exited()
		enteredBodies.erase(body.get_instance_id())
