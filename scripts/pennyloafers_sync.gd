#Script taken from pennyloafers here: https://forum.godotengine.org/t/p2p-networked-physics-inaccuracy-seeking-help/45340
#Thank you. Syncing physics is a nightmare
class_name PhysicsSynchronizer
extends MultiplayerSynchronizer

@onready var sync_object : PhysicsBody2D = get_node(root_path)
@onready var body_state : PhysicsDirectBodyState2D = \
	PhysicsServer2D.body_get_direct_state( sync_object.get_rid() )
@export_category("SyncedVars")
@export var sync_pos   : Vector2
@export var sync_lvel  : Vector2
@export var sync_avel  : float
@export var sync_rot  : float
@export var sync_frame : int = 0

var ring_buffer:PhysicsRingBuffer = PhysicsRingBuffer.new()

var last_frame = -1
var set_num = 0

enum {
	ORIGIN,
	LIN_VEL,
	ANG_VEL,
	ROT, # the quaternion is used for an optimized rotation state
}


func _ready():
	var config = SceneReplicationConfig.new()

	config.add_property("PhysicsSynchronizer:sync_pos")
	config.add_property("PhysicsSynchronizer:sync_lvel")
	config.add_property("PhysicsSynchronizer:sync_avel")
	config.add_property("PhysicsSynchronizer:sync_rot")
	config.add_property("PhysicsSynchronizer:sync_frame")

	replication_config = config
	
	synchronized.connect(_on_synchronized)

func _exit_tree():
	ring_buffer.free()
	replication_config.free()

#copy state to array
func get_state(state : PhysicsDirectBodyState2D ):
	sync_pos = state.transform.origin
	sync_rot = state.transform.get_rotation()
	sync_lvel = state.linear_velocity
	sync_avel = state.angular_velocity


#copy array to state
func set_state(state : PhysicsDirectBodyState2D, data:Array ):
	state.transform = Transform2D(data[ROT], data[ORIGIN])
	state.linear_velocity = data[LIN_VEL]
	state.angular_velocity = data[ANG_VEL]


func get_physics_body_info():
	# server copy for sync
	get_state( body_state )


func set_physics_body_info():
	# client rpc set from server
	var data :Array = ring_buffer.remove()
	while data.is_empty():
		return
	set_state( body_state, data )


func _physics_process(_delta):
	if is_multiplayer_authority():
		sync_frame += 1
		get_physics_body_info()
	else:
		set_physics_body_info()


# make sure to wire the "synchronized" signal to this function
func _on_synchronized():
	if is_previouse_frame():
		return
	ring_buffer.add([
		sync_pos,
		sync_lvel,
		sync_avel,
		sync_rot,
	])


func is_previouse_frame() -> bool:
	if sync_frame <= last_frame:
		print("previous frame %d %d" % [sync_frame, last_frame] )
		return true
	else:
		last_frame = sync_frame
		return false

class PhysicsRingBuffer extends RingBuffer:
	func _interpolate(from:Array, to:Array, percentage:float) -> Array:
		var frame:Array = [
			from[ORIGIN].lerp(to[ORIGIN], percentage),
			from[LIN_VEL].lerp(to[LIN_VEL], percentage),
			lerp(from[ANG_VEL], to[ANG_VEL], percentage),
			lerp_angle(from[ROT], to[ROT], percentage)
		]
		return frame
