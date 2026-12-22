extends Node

@export var tubeClient: TubeClient

@export_category("MenuButtons")
@export var mainMenu: CanvasItem
@export var lobbyMenuResource: Resource

var sessionMenu: CanvasItem

func openHostGame():
	
	mainMenu.hide()
	
	sessionMenu = lobbyMenuResource.instantiate()
	sessionMenu.tubeClient = tubeClient
	add_child(sessionMenu)
	
	tubeClient.create_session()

func sessionClosed():
	if(sessionMenu != null):
		remove_child(sessionMenu)
		sessionMenu.queue_free()
	
	mainMenu.show()
