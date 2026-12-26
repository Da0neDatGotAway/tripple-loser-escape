extends Node2D

@export var contribution_p := 500
@export var contribution_d := 60
@export var drag := 0.0
@export var targetRotation :=  0.0

@export var laser_transform: Node2D

var rotationalVelocity = 0.0

var lastError := 0.0

func _process(delta: float) -> void:
	var error := angle_difference(laser_transform.global_rotation, targetRotation)
	
	var D := ((error - lastError)/delta) * contribution_d
	
	rotationalVelocity += ((error * contribution_p) + D) * delta
	
	lastError = error
	
	laser_transform.rotate(rotationalVelocity * delta)
	rotationalVelocity = move_toward(rotationalVelocity, 0, drag * delta)
