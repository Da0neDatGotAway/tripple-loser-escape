extends RigidBody2D


func isLocalPlayer() -> bool:
	if(self.get_parent().get_node("LocalPlayerController") != null):
		return true
	return false
