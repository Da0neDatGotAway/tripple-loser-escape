extends Node2D

signal laser_entered
signal laser_exited
signal laser_entered_all
signal laser_exited_all

var laserCount := 0: set = laserCountChanged

func _laser_entered():
	laser_entered.emit()
	laserCount += 1
	
func _laser_exited():
	laser_exited.emit()
	laserCount -= 1

#This method doesn't really need this but why not
#(If we have multiple areas this stops functioning
func laserCountChanged(new_value: int):
	if laserCount == 0 && new_value > 0:
		laser_entered_all.emit()
	elif laserCount > 0 && new_value == 0:
		laser_exited_all.emit()
	laserCount = new_value
