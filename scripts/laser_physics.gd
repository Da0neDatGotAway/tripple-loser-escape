extends RayCast2D

@export var varIgnoreCollisions: Array[CollisionObject2D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for collider in varIgnoreCollisions:
		add_exception(collider)
