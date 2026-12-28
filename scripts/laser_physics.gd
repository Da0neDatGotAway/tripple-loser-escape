extends RayCast2D

@export var collisionDetector: Area2D
@export var varIgnoreCollisions: Array[CollisionObject2D]
@export_category("Script Controlled")
@export var emmitting = false: set = onEmmittingChanged

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for collider in varIgnoreCollisions:
		add_exception(collider)

func _process(_delta: float) -> void:
	collisionDetector.global_position = get_collision_point()

func onEmmittingChanged(new_value: bool) -> void:
	collisionDetector.emmitting = new_value
