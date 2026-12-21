extends Area2D

@export var serverOnly := true
@export var playersDontTrigger := false
@export var localPlayerOnly := false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(object: Node2D):
	if object is RigidBody2D:
		var body := object as RigidBody2D
		if(body.get_groups().has("player")):
			if(playersDontTrigger): return
			if(localPlayerOnly && !body.isLocalPlayer()): return
		trigger(body)

func trigger(body: RigidBody2D):
	return
