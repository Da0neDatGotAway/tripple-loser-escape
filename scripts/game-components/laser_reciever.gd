extends Node2D

signal activate
signal deactivate

@export var serverControlled := true
@export_category("Script Controlled")
@export var is_active := false

func _ready() -> void:
	requestState.rpc_id(1)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _activate():
	if !serverControlled:
		activate.emit()
		is_active = true
	elif multiplayer.is_server():
		syncEmitServer.rpc(true)
	
func _deactivate():
	if !serverControlled:
		deactivate.emit()
		is_active = false
	elif multiplayer.is_server():
		syncEmitServer.rpc(false)
	
@rpc("any_peer", "call_remote", "reliable")
func requestState():
	if multiplayer.is_server():
		syncEmitServer.rpc_id(multiplayer.get_remote_sender_id(), is_active)
	
@rpc("authority", "call_local", "reliable")
func syncEmitServer(emit: bool) -> void:
	#This might cause as many bugs as it fixes,
	#but this was a bug, and I fixed it.
	if is_active == emit:
		return
	if emit == true:
		activate.emit()
		is_active = true
	else:
		deactivate.emit()
		is_active = false
