#From https://www.gdquest.com/library/laser_2d/ Thank you so much. You can also find a library of effects here https://github.com/gdquest-demos/godot-visual-effects/tree/master
#Color(0.0, 0.823, 2.195) This is the color for the blue player
extends RayCast2D

## Speed at which the laser extends when first fired, in pixels per second.
@export var cast_speed := 7000.0
## Maximum length of the laser in pixels.
@export var max_length := 1400.0
## Distance in pixels from the origin to start drawing and firing the laser.
@export var start_distance := 40.0
## Base duration of the tween animation in seconds.
@export var growth_time := 0.1
@export var color := Color.WHITE: set = set_color

## If `true`, the laser is firing.
@export var is_casting := false: set = set_is_casting

@export var glowLine: Line2D
@export var whiteLine: Line2D

@export var casting_particles: GPUParticles2D
@export var collision_particles: GPUParticles2D
@export var beam_particles: GPUParticles2D

@export var varIgnoreCollisions: Array[CollisionObject2D]

var tween: Tween = null

@onready var glowWidth := glowLine.width
@onready var whiteWidth := whiteLine.width

func _ready() -> void:
	set_color(color)
	set_is_casting(is_casting)
	glowLine.set_point_position(0, Vector2.RIGHT * start_distance)
	glowLine.set_point_position(1, Vector2.ZERO)
	glowLine.visible = false
	whiteLine.set_point_position(0, Vector2.RIGHT * start_distance)
	whiteLine.set_point_position(1, Vector2.ZERO)
	whiteLine.visible = false
	for collider in varIgnoreCollisions:
		add_exception(collider)


func _physics_process(delta: float) -> void:
	target_position.x = move_toward(
		target_position.x,
		max_length,
		cast_speed * delta
	)

	var laser_end_position := target_position
	force_raycast_update()

	if is_colliding():
		laser_end_position = to_local(get_collision_point())
		collision_particles.position = laser_end_position
		collision_particles.rotation = get_collision_normal().angle() - (PI/2)
		collision_particles.emitting = is_casting
	else:
		collision_particles.emitting = false
		
	beam_particles.position = laser_end_position * 0.5
	beam_particles.process_material.emission_box_extents.x = laser_end_position.length() * 0.5

	glowLine.set_point_position(1, laser_end_position)
	whiteLine.set_point_position(1, laser_end_position)


func set_is_casting(new_value: bool) -> void:
	if is_casting == new_value:
		return
	is_casting = new_value

	set_physics_process(is_casting)

	if not glowLine or not whiteLine:
		return

	if is_casting:
		var laser_start := Vector2.RIGHT * start_distance
		glowLine.set_point_position(0, laser_start)
		glowLine.set_point_position(1, laser_start)
		whiteLine.set_point_position(0, laser_start)
		whiteLine.set_point_position(1, laser_start)
		appear()
	else:
		target_position = Vector2.ZERO
		disappear()


func appear() -> void:
	glowLine.visible = true
	whiteLine.visible = true
	casting_particles.emitting = true
	beam_particles.emitting = true
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(glowLine, "width", glowWidth, growth_time * 2.0).from(0.0)
	tween.tween_property(whiteLine, "width", whiteWidth, growth_time * 2.0).from(0.0)


func disappear() -> void:
	collision_particles.emitting = false
	beam_particles.emitting = false
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(glowLine, "width", 0.0, growth_time).from_current()
	tween.tween_callback(glowLine.hide)
	tween.tween_property(whiteLine, "width", 0.0, growth_time).from_current()
	tween.tween_callback(whiteLine.hide)
	tween.tween_callback(hideCastingParticle)

func hideCastingParticle():
	casting_particles.emitting = false

func set_color(new_color: Color) -> void:
	color = new_color
	if glowLine != null:
		glowLine.modulate = new_color
	if casting_particles != null:
		casting_particles.modulate = new_color
	if collision_particles != null:
		collision_particles.modulate = new_color
	if beam_particles != null:
		beam_particles.modulate = new_color
