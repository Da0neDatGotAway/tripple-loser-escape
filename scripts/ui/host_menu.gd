extends Node

@export var tubeClient: TubeClient

@export_category("MenuButtons")
@export var mainMenu: CanvasItem
@export var joinPanel: CanvasItem
@export var sessionEntry: TextEdit
@export var lobbyMenuResource: PackedScene

var sessionMenu: CanvasItem

func _ready() -> void:
	tubeClient.error_raised.connect(sessionError)
	tubeClient.session_left.connect(sessionClosed)

func openHostGame():
	
	mainMenu.hide()
	joinPanel.hide()
	
	sessionMenu = lobbyMenuResource.instantiate()
	sessionMenu.tubeClient = tubeClient
	add_child(sessionMenu)
	
	tubeClient.create_session()

func openJoinMenu():
	joinPanel.show()
	sessionEntry.text = ""

func openJoinGame():
	
	mainMenu.hide()
	joinPanel.hide()
	
	sessionMenu = lobbyMenuResource.instantiate()
	sessionMenu.tubeClient = tubeClient
	add_child(sessionMenu)
	
	tubeClient.join_session(sessionEntry.text)

func sessionError(_w, _s):
	sessionClosed()

func sessionClosed():
	joinPanel.hide()
	if(sessionMenu != null):
		remove_child(sessionMenu)
		sessionMenu.queue_free()
	
	mainMenu.show()
