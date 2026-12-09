class_name PlayerState
extends FSMState

func _enter() -> void:
	pass

func _exit() -> void:
	pass

func _update(_delta: float) -> void:
	pass

#Control moving and changing state to run
#Return true if moving
func control_moving() -> bool:
	var dir: float = obj.get_movement_axis()
	var is_moving: bool = abs(dir) > 0.1
	if is_moving:
		dir = sign(dir)
		obj.change_direction(dir)
		obj.velocity.x = obj.movement_speed * dir
		if obj.is_on_floor():
			change_state(fsm.states.run)
		return true
	else:
		obj.velocity.x = 0
	return false

#Control jumping
#Return true if jumping
func control_jump() -> bool:
	if obj.jump_buffer_timer > 0.0 and obj.coyote_timer > 0.0:
		obj.jump_buffer_timer = 0.0
		obj.coyote_timer = 0.0
		change_state(fsm.states.jump)
		return true
	return false


func control_dash() -> bool:
	if Input.is_action_just_pressed("dash") and obj.can_dash:
		obj.can_dash = false 
		change_state(fsm.states.dash)
		return true
	return false
