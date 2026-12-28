extends Node2D

@export var emmitting = false
@export_category("local")
@export var laserVisual: RayCast2D
@export var laserPhysics: RayCast2D
@export_category("settings")
@export var pushForce := 20.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if emmitting:
		laserVisual.is_casting = true
		laserPhysics.emmitting = true
	else:
		laserVisual.is_casting = false
		laserPhysics.emmitting = false

# If I have time, make this instead use an offest for all object of where the player was the frame they fired on their client 
# (or maybe since we don't care about security at all just make a packet for what was hit) 
func _physics_process(_delta: float) -> void:
	if emmitting:
		var hitObject := laserPhysics.get_collider()
		if hitObject != null:
			if hitObject is RigidBody2D:
				var relativeHit = hitObject.global_position - laserPhysics.get_collision_point()
				var pushDir = -1 * (laserPhysics.global_position - laserPhysics.get_collision_point()).normalized()
				hitObject.apply_force(pushDir * pushForce, relativeHit)
