@tool
extends AnimationTree

@export var laserReciever: Node
@export var transitionTime = 0.1

var lastValue = false
var transition = false
var value = 0.0: set = onValueChanged

func _ready() -> void:
	#apparently you use get on scripts beause it just is null
	if laserReciever != null:
		var getActive = laserReciever.get("is_active")
		if getActive != null && getActive:
			lastValue = true
			value = 1.0
			transition = true

func _process(delta: float) -> void:
	if laserReciever == null:
		return
	var getActive = laserReciever.get("is_active")
	if getActive != null && getActive != lastValue:
		if !lastValue:
			transition = true
		else:
			transition = false
		lastValue = getActive
	if transition && value < 1.0:
		value = min(value + delta/transitionTime, 1.0)
	elif !transition && value > 0.0:
		value = max(value - delta/transitionTime, 0.0)
		
func onValueChanged(new_value: float) -> void:
	value = new_value
	set("parameters/blend_position", new_value)
