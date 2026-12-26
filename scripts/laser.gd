extends Node2D

@export var emmitting = false
@export_category("local")
@export var laserVisual: RayCast2D

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if emmitting:
		laserVisual.is_casting = true
	else:
		laserVisual.is_casting = false
