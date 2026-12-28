extends MultiplayerSpawner

@export var playerScene: PackedScene
@export var players: Node
@export_category("More Stuff")
@export var laserColors: Array[Color]
@export_category("scripts edit")

var playerNodeDic: Dictionary[int, Node] = {}
var playersColorDic: Dictionary[int, int] = {}

func _ready() -> void:
	self.spawned.connect(playerSpawned)

func startServer() -> void:
		if multiplayer.is_server():
			# spawn for already-connected + future peers
			if !(multiplayer.peer_connected.is_connected(spawnPlayer)):
				multiplayer.peer_connected.connect(spawnPlayer)
			if !(multiplayer.peer_disconnected.is_connected(removePlayer)):
				multiplayer.peer_disconnected.connect(removePlayer)
			#I should add a clear/server stop here
			# spawn the host's player
			spawnPlayer(multiplayer.get_unique_id()) 

func stopServer():
	for player in players.get_children():
		var removeID := int(player.name)
		playerNodeDic.erase(removeID)
		playersColorDic.erase(removeID)
		players.remove_child(player)
		player.queue_free()

func spawnPlayer(peer_id: int) -> void:
	var player := playerScene.instantiate()
	# name = peer id, used for authority
	player.name = str(peer_id)
	if(player.name == str(multiplayer.get_unique_id())):
		player.getPlayerScript().setLocal()
	playerNodeDic[peer_id] = player
	
	#why did I do it like this.
	var possiblePickColors := laserColors.duplicate()
	for value in playersColorDic.values():
		if value != null && value != -1 && value < laserColors.size():
			possiblePickColors.erase(laserColors[value])
	#WHAT EVEN ARE TYPES IN THIS LANGUAGE. SCREW YOU PYTHON. YOU TOO JAVASCRIPT
	var pickColor = null
	if possiblePickColors.size() > 0:
		pickColor = possiblePickColors[0]
	var pickIndex = laserColors.find(pickColor) if pickColor != null else -1
	if pickIndex != -1:
		playersColorDic[peer_id] = pickIndex
	
	setChildrenAuthority(player, peer_id)
	players.add_child(player, true)
	resendColors()

func playerSpawned(node) -> void:
	var peerID: int = int(node.name)
	if(peerID != 1):
		setChildrenAuthority(node, peerID)
		if(peerID == multiplayer.get_unique_id()):
			node.getPlayerScript().setLocal()

func removePlayer(peer_id: int):
	var player = playerNodeDic[peer_id]
	playerNodeDic.erase(peer_id)
	playersColorDic.erase(peer_id)
	if(player != null):
		players.remove_child(player)
		player.queue_free()

func resendColors():
	var sendColorPeers: Array[int] = []
	var sendColors: Array[Color] = []
	for key in playersColorDic.keys():
		var colorIndex = playersColorDic[key]
		if colorIndex != null && colorIndex != -1 && colorIndex < laserColors.size():
			sendColorPeers.append(key)
			sendColors.append(laserColors[colorIndex])
	sendPlayerColors.rpc(sendColorPeers, sendColors)

@rpc("authority", "reliable", "call_local")
func sendPlayerColors(peer_ids: Array[int], colors: Array[Color]):
		if peer_ids.size() == colors.size():
			for player in players.get_children():
				var peerIndex = peer_ids.find(int(player.name))
				if peerIndex != -1:
					player.getPlayerScript().setColor(colors[peerIndex])

func setChildrenAuthority(node: Node, peerID: int):
	node.set_multiplayer_authority(peerID)
	
	for child in node.get_children():
		setChildrenAuthority(child, peerID)
