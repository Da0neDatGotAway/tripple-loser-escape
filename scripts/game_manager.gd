extends Node

enum NetworkState { DISABLED, HOST, JOIN }
enum GameState { NONE, WAITING, STARTED }

@export var tubeClient: TubeClient
@export var levelHolder: Node2D
@export var playerHolder: Node2D
@export var levels: Array[PackedScene]

var networkState: NetworkState = NetworkState.DISABLED
var gameState: GameState = GameState.NONE
var activeLevels: Array[int] = []

var colors := [0,1,2]

var inputPaused = false
#Settings
var settings := Settings.new()

#Connection logic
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
		
func peerDisconnected(_peerID: int):
	if networkState == NetworkState.HOST && gameState == GameState.WAITING:
		resetGame()

#Game logic
func resetGame():
	if networkState == NetworkState.HOST:
		#This isn't the right way of handnling this but IDC
		syncLevels.rpc([])
		syncLevels.rpc([0])
		
func updateGameState(newGameState: int):
	if networkState == NetworkState.HOST:
		gameState = newGameState as GameState
		syncGameState.rpc(gameState)

#RPCS
@rpc("authority", "reliable", "call_local")
func syncGameState(sentGameState: int):
	self.gameState = sentGameState as GameState

@rpc("authority", "reliable", "call_local")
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

func pauseInput():
	inputPaused = true

func resumeInput():
	inputPaused = false
	
func getInputPaused() -> bool:
	return inputPaused

func hostGameConfiguration():
	networkState = NetworkState.HOST
	gameState = GameState.WAITING
func joinGameConfiguration():
	networkState = NetworkState.JOIN
	gameState = GameState.WAITING
func stopGameConfiguration():
	networkState = NetworkState.DISABLED
	gameState = GameState.NONE
