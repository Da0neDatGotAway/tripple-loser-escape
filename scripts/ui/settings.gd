extends ColorRect

@onready var settings = get_tree().root.get_child(0).settings
	
func updateToggleLaser(new_value: bool) -> void:
	settings.toggleLaser = new_value
