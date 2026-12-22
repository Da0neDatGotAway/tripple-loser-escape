extends VBoxContainer

@export var tubeClient: TubeClient

@onready var lobbyID := $LobbyID

var noClient := true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if noClient && tubeClient != null:
		if tubeClient.state != 0:
			tubeSessionOpened()
		else:
			tubeClient.session_created.connect(tubeSessionOpened)

func tubeSessionOpened() -> void:
	if(tubeClient.session_created.is_connected(tubeSessionOpened)):
		tubeClient.session_created.disconnect(tubeSessionOpened)
	lobbyID.text = tubeClient.session_id
