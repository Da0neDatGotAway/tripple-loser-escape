extends Control

@export var tubeClient: TubeClient
@export_category("local")
@export var lobbyID: Button

var noClient := true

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

func tubeSessionOpened() -> void:
	if(tubeClient.session_created.is_connected(tubeSessionOpened)):
		tubeClient.session_created.disconnect(tubeSessionOpened)
	if(tubeClient.session_joined.is_connected(tubeSessionOpened)):
		tubeClient.session_joined.disconnect(tubeSessionOpened)
	lobbyID.text = tubeClient.session_id
	
func closeGame() -> void:
	tubeClient.leave_session()
	
func toggleHide() -> void:
	if self.visible:
		self.hide()
		return
	self.show()
