extends RigidBody2D

@export var localController: Node2D
@export var networkSyncHertz: int = 60

func isLocalPlayer() -> bool:
	if(localController != null && localController.process_mode != Node.PROCESS_MODE_DISABLED):
		return true
	return false

func setLocal():
	localController.process_mode = Node.PROCESS_MODE_INHERIT
