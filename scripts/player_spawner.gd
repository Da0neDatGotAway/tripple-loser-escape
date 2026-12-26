extends MultiplayerSpawner

@export var playerScene: PackedScene
@export var players: Node

var playerNodeDic: Dictionary[int, Node] = {}

func _ready() -> void:
	self.spawned.connect(playerSpawned)

func startServer() -> void:
		if multiplayer.is_server():
			# spawn for already-connected + future peers
			if !(multiplayer.peer_connected.is_connected(spawnPlayer)):
				multiplayer.peer_connected.connect(spawnPlayer)
			if !(multiplayer.peer_disconnected.is_connected(removePlayer)):
				multiplayer.peer_disconnected.connect(removePlayer)
			# spawn the host's player
			spawnPlayer(multiplayer.get_unique_id()) 

func stopServer():
	for player in players.get_children():
		players.remove_child(player)
		player.queue_free()

func spawnPlayer(peer_id: int) -> void:
	var player := playerScene.instantiate()
	# name = peer id, used for authority
	player.name = str(peer_id)
	if(player.name == str(multiplayer.get_unique_id())):
		player.getPlayerScript().setLocal()
	playerNodeDic[peer_id] = player
	setChildrenAuthority(player, peer_id)
	players.add_child(player, true)

func playerSpawned(node) -> void:
	var peerID: int = int(node.name)
	if(peerID != 0):
		setChildrenAuthority(node, peerID)
		if(peerID == multiplayer.get_unique_id()):
			node.getPlayerScript().setLocal()

func removePlayer(peer_id: int):
	var player = playerNodeDic[peer_id]
	if(player != null):
		players.remove_child(player)
		player.queue_free()

func setChildrenAuthority(node: Node, peerID: int):
	node.set_multiplayer_authority(peerID)
	
	for child in node.get_children():
		setChildrenAuthority(child, peerID)
