class_name LaserSynchronizer
extends MultiplayerSynchronizer

@onready var sync_laser : Node2D = get_node(root_path)
@export_category("SyncedVars")
@export var sync_rot := 0.0
@export var sync_enabled := false
@export var sync_frame : int = 0

var ring_buffer: LaserRingBuffer = LaserRingBuffer.new()

var last_frame = -1
var set_num = 0

func _ready():
	var config = SceneReplicationConfig.new()

	config.add_property("LaserSynchronizer:sync_rot")
	config.add_property("LaserSynchronizer:sync_enabled")
	config.add_property("LaserSynchronizer:sync_frame")

	replication_config = config
	synchronized.connect(_on_synchronized)
	
enum {
	ROT
}

func _process(_delta):
	if is_multiplayer_authority():
		sync_frame += 1
		get_state()
	else:
		set_state()
	
func _on_synchronized():
	if is_previouse_frame():
		return
	ring_buffer.add([
		sync_rot
	])
	sync_laser.emmitting = sync_enabled

func _exit_tree():
	ring_buffer.free()
	replication_config.free()
	
func get_state():
	sync_rot = sync_laser.rotation
	sync_enabled = sync_laser.emmitting
	
func set_state():
	var data :Array = ring_buffer.remove()
	while data.is_empty():
		return
	
	sync_laser.rotation = data[ROT]

func is_previouse_frame() -> bool:
	if sync_frame <= last_frame:
		print("previous frame %d %d" % [sync_frame, last_frame] )
		return true
	else:
		last_frame = sync_frame
		return false

class LaserRingBuffer extends RingBuffer:
	func _interpolate(from:Array, to:Array, percentage:float) -> Array:
		var frame:Array = [
			lerp_angle(from[ROT], to[ROT], percentage)
		]
		return frame
