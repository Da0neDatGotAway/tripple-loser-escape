extends Node2D

@export_group("Movement")
@export var maxMoveSpeed := 200
@export var groundMoveSpeed := 20*60
@export var airMoveSpeed := 10*60
@export var jumpForce := 20000.0
@export var friction := 900

@export_group("Laser")
@export var groundForce := 35000
@export var airForce := 100000
@export var maxEnabledTurnSpeed := 300.0
@export var resistance := 700.0
@export var resistanceFalloff := 1000.0

@onready var playerBody := $"../PlayerRigidbody"
@onready var groundDetection := $"../PlayerRigidbody/JumpBox"
@onready var laser := $LaserRotationController

@onready var gameManager = get_tree().root.get_child(0)
var firing = false

func _process(delta: float) -> void:
	var mouseDir: Vector2 = get_global_mouse_position() - laser.laser_transform.global_position
	laser.drag = move_toward(laser.drag, 0, resistanceFalloff * delta)
	if !gameManager.getInputPaused():
		laser.targetRotation = Vector2.RIGHT.angle_to(mouseDir)
	if gameManager.settings.toggleLaser:
		if is_action_just_pressed("fire_1"):
			firing = !firing
	else:
		firing = is_action_pressed("fire_1")
	#update visuals
	laser.laser_transform.emmitting = firing

func _physics_process(delta: float) -> void:
	var wishDir := 0.0
	var grounded := true
	if is_action_pressed("move_left"):
		wishDir -= 1
	if is_action_pressed("move_right"):
		wishDir += 1
	
	if isOnGround():
		playerBody.linear_velocity = playerBody.linear_velocity.move_toward(Vector2.ZERO, friction * delta)
		if is_action_just_pressed("jump"):
			playerBody.apply_force(-jumpForce * playerBody.global_transform.y)
	else:
		grounded = false
	
	var direction = (playerBody.global_transform.x * wishDir)
	var axisSpeed = direction.dot(playerBody.linear_velocity)
	if axisSpeed < maxMoveSpeed:
		playerBody.linear_velocity = playerBody.linear_velocity + (direction * (groundMoveSpeed if grounded else airMoveSpeed) * delta)

	if firing:
		playerBody.apply_force(laser.laser_transform.global_transform.x * -(groundForce if grounded else airForce))
		laser.drag = resistance
		laser.maxTurnSpeed = maxEnabledTurnSpeed
	else:
		laser.maxTurnSpeed = -1

func isOnGround() -> bool:
	if playerBody.linear_velocity.dot(playerBody.global_transform.y.normalized()) >= -200:
		for body in groundDetection.get_overlapping_bodies():
			if body != playerBody:
				return true
	return false

func is_action_pressed(action: String) -> bool:
	if !gameManager.getInputPaused():
		return Input.is_action_pressed(action)
	return false
		
func is_action_just_pressed(action: String) -> bool:
	if !gameManager.getInputPaused():
		return Input.is_action_just_pressed(action)
	return false
