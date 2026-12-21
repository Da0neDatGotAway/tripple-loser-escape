extends "res://scripts/triggers/trigger.gd"

@export var outputLocation: Node2D

func trigger(body: RigidBody2D):
	PhysicsServer2D.body_set_state(body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D.IDENTITY.translated(outputLocation.global_position))
