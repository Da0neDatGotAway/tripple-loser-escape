extends Area2D

@export var triggerOnce:= false
@export_category("Trigger Settings")
@export var serverOnly := false
@export var playersDontTrigger := false
@export var localPlayerOnly := false

var triggered := false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(object: Node2D):
	if object is RigidBody2D:
		if triggerOnce && triggered:
			return
		if serverOnly && !(multiplayer.is_server()):
			return
		var body := object as RigidBody2D
		if(body.get_groups().has("player")):
			if(playersDontTrigger): return
			if(localPlayerOnly && !body.isLocalPlayer()): return
		triggered = true
		trigger(body)

func trigger(_body: RigidBody2D):
	return
