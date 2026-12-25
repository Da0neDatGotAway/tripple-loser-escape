extends Node

enum NetworkState { DISABLED, HOST, JOIN }

@export var tubeClient: TubeClient
@export var levelHolder: Node2D
@export var playerHolder: Node2D
@export var levels: Array[PackedScene]

var networkState: NetworkState = NetworkState.DISABLED
var activeLevels: Array[int] = []

var colors := [0,1,2]

func startHost():
	hostGameConfiguration()
	syncLevels([0])
	
func joinGame():
	joinGameConfiguration()

func connectionError(_w, _s):
	stop()

func stop():
	stopGameConfiguration()
	for child in levelHolder.get_children():
		levelHolder.remove_child(child)
		child.queue_free()
	activeLevels.clear()
	for child in playerHolder.get_children():
		playerHolder.remove_child(child)
		child.queue_free()

func peerConnected(_peerID: int):
	if networkState == NetworkState.HOST:
		syncLevels.rpc(self.activeLevels)
		
#func peerDisconnected(_peerID: int):
#	if networkState == NetworkState.HOST:
#		connectedPlayerCount -= 1

@rpc("authority", "reliable")
func syncLevels(hostsLevels: Array[int]):
	var removedLevels: Array[int] = activeLevels.duplicate()
	print("Recieved levels update: ", hostsLevels)
	for level in hostsLevels:
		if level < self.levels.size():
			var index = removedLevels.find(level)
			if index != -1:
				removedLevels.remove_at(index)
			else:
				activeLevels.append(level)
				var instansiated = self.levels[level].instantiate()
				instansiated.name = str(level)
				levelHolder.add_child(instansiated)
		else:
			stop()
			return
	for nodeLevel in levelHolder.get_children():
		for level in removedLevels:
			if str(level) == nodeLevel.name:
				activeLevels.erase(level)
				levelHolder.remove_child(nodeLevel)
				nodeLevel.queue_free()

func hostGameConfiguration():
	networkState = NetworkState.HOST
func joinGameConfiguration():
	networkState = NetworkState.JOIN
func stopGameConfiguration():
	networkState = NetworkState.DISABLED
