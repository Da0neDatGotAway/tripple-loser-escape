extends Node

enum GameState { DISABLED, HOST, JOIN }

@export var levelHolder: Node2D
@export var levels: Array[PackedScene]

var gameState: GameState = GameState.DISABLED
var activeLevels: Array[int] = []

func startHost():
	hostGameConfiguration()
	syncLevels([0])
	
func joinGame():
	joinGameConfiguration()
	
func stop():
	stopGameConfiguration()
	for child in levelHolder.get_children():
		levelHolder.remove_child(child)
		child.queue_free()
	activeLevels.clear()

func peerConnected(peerID: int):
	if gameState == GameState.HOST:
		syncLevels.rpc(self.activeLevels)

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
	gameState = GameState.HOST
func joinGameConfiguration():
	gameState = GameState.JOIN
func stopGameConfiguration():
	gameState = GameState.DISABLED
