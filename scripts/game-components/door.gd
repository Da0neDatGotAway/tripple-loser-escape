extends Node2D

@export var animationPlayer: AnimationPlayer
@export_category("Script")
@export var openAnim := ""
@export var closeAnim := ""
@export var openSpeed := 1.0
@export var closeSpeed := 1.0

func open():
	var playBackwards = false
	if(openSpeed < 0):
		playBackwards = true
	animationPlayer.play(openAnim, -1, openSpeed, playBackwards)
	
func close():
	var playBackwards = false
	if(closeSpeed < 0):
		playBackwards = true
	animationPlayer.play(closeAnim, -1, closeSpeed, playBackwards)
