extends MultiplayerSpawner

@export var playerScene: PackedScene
@export var players: Node

# Called when the node enters the scene tree for the first time.
func startServer() -> void:
		if multiplayer.is_server():
			# spawn for already-connected + future peers
			multiplayer.peer_connected.connect(spawnPlayer)
			# spawn the host's player
			spawnPlayer(multiplayer.get_unique_id()) 


func spawnPlayer(peer_id: int) -> void:
	var player := playerScene.instantiate()
	# name = peer id, used for authority
	player.name = str(peer_id)
	player.getPlayerScript().setLocal()
	players.add_child(player, true)
