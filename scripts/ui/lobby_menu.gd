#I know that putting a random comment in a game jam game is not the correct place to put it, but I had family health issues come up. It sucks a lot. Scope has to be cut.
extends Control

@export var tubeClient: TubeClient
@export var settingsMenu: CanvasItem
@export_category("local")
@export var lobbyID: Button
@export var playerList: CanvasItem
@export var playerEntry: PackedScene
#This sucks but I don't know how else to do this. Rich text labels are not doing what I expect
#additionally learning godot as I go so some things are way too hardcoded. Lobby size should be able to be defined in one place elsewhere and we just use that but whatever. It's tripple laser. It's not changing.
@export var playerLabelStartText: String
@export var PlayerLabel: Label
@export var playerLabelEndText: String

var noClient := true
var playerHolder: Node2D = null

var entryList: Dictionary[String, Node] = {}

@onready var gameManager = get_tree().root.get_child(0)

func _ready() -> void:
	gameManager.pauseInput()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggleHide()
	if noClient && tubeClient != null:
		noClient = true
		if tubeClient.state != 0:
			tubeSessionOpened()
		else:
			tubeClient.session_created.connect(tubeSessionOpened)
			tubeClient.session_joined.connect(tubeSessionOpened)
	if playerHolder == null:
		playerHolder = get_tree().root.get_child(0).playerHolder
		
		playerHolder.child_entered_tree.connect(addPlayerEntry)
		playerHolder.child_exiting_tree.connect(removePlayerEntry)

func tubeSessionOpened() -> void:
	if(tubeClient.session_created.is_connected(tubeSessionOpened)):
		tubeClient.session_created.disconnect(tubeSessionOpened)
	if(tubeClient.session_joined.is_connected(tubeSessionOpened)):
		tubeClient.session_joined.disconnect(tubeSessionOpened)
	lobbyID.text = tubeClient.session_id
	
func addPlayerEntry(player: Node) -> void:
	var adding = playerEntry.instantiate()
	adding.playerName.text = "Player " + player.name
	entryList[player.name] = adding
	playerList.add_child(adding)
	updatePlayerCountText()
	
func removePlayerEntry(player: Node) -> void:
	if entryList.has(player.name):
		var removing = entryList[player.name]
		entryList.erase(player.name)
		playerList.remove_child(removing)
		removing.queue_free()
		updatePlayerCountText()
		
func updatePlayerCountText():
	PlayerLabel.text = playerLabelStartText+str(entryList.size())+playerLabelEndText
	
func closeGame() -> void:
	tubeClient.leave_session()
	
func toggleHide() -> void:
	settingsMenu.hide()
	if self.visible:
		gameManager.resumeInput()
		self.hide()
		return
	self.show()
	gameManager.pauseInput()
	
func settings() -> void:
	settingsMenu.show()
