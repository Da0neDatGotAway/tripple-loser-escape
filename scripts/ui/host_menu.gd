extends Node

@export var tubeClient: TubeClient

@export_category("MenuButtons")
@export var mainMenu: CanvasItem
@export var joinPanel: CanvasItem
@export var creditsPanel: CanvasItem
@export var sessionEntry: TextEdit
@export var settings: CanvasItem
@export var lobbyMenuResource: PackedScene

var connectedPlayerCount := 1
var sessionMenu: CanvasItem

func _ready() -> void:
	tubeClient.error_raised.connect(sessionError)
	tubeClient.session_left.connect(sessionClosed)

func openHostGame():
	
	mainMenu.hide()
	joinPanel.hide()
	creditsPanel.hide()
	settings.hide()
	
	sessionMenu = lobbyMenuResource.instantiate()
	sessionMenu.tubeClient = tubeClient
	sessionMenu.settingsMenu = settings
	add_child(sessionMenu)
	settings.get_parent().move_child(settings, -1)
	
	tubeClient.create_session()

func openJoinMenu():
	joinPanel.show()
	settings.hide()
	creditsPanel.hide()
	sessionEntry.text = ""

func openJoinGame():
	
	mainMenu.hide()
	joinPanel.hide()
	creditsPanel.hide()
	settings.hide()
	
	sessionMenu = lobbyMenuResource.instantiate()
	sessionMenu.tubeClient = tubeClient
	sessionMenu.settingsMenu = settings
	add_child(sessionMenu)
	settings.get_parent().move_child(settings, -1)
	
	tubeClient.join_session(sessionEntry.text)

func sessionError(_w, _s):
	sessionClosed()

func peerConnected(_peerID: int) -> void:
	connectedPlayerCount += 1
	if connectedPlayerCount >= 3:
		tubeClient.refuse_new_connections = true
		
func peerDisconnected(_peerID: int) -> void:
	connectedPlayerCount -= 1
	if connectedPlayerCount <= 2:
		tubeClient.refuse_new_connections = false

func sessionClosed():
	connectedPlayerCount = 1
	tubeClient.refuse_new_connections = false
	joinPanel.hide()
	settings.hide()
	creditsPanel.hide()
	if(sessionMenu != null):
		remove_child(sessionMenu)
		sessionMenu.queue_free()
	
	mainMenu.show()
