extends Node2D

signal target_count_gained
signal target_count_lost

@export var targetCount: int = 1

var count: int = 0

func _ready() -> void:
	push_error("target count ")

func add_count():
	count += 1
	if count == targetCount:
		target_count_gained.emit()
	
func remove_count():
	count -= 1
	if count == targetCount - 1:
		target_count_lost.emit()
