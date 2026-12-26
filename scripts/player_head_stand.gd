extends AnimatableBody2D

@export var followRigidbody: RigidBody2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_collision_exception_with(followRigidbody)

func _physics_process(_delta: float) -> void:
	self.global_position = followRigidbody.global_position
