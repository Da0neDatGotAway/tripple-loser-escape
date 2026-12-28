extends Node2D

signal activate
signal deactivate

@export var is_active := false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _activate():
	activate.emit()
	is_active = true
	
func _deactivate():
	deactivate.emit()
	is_active = false
