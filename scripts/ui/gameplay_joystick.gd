extends Node2D

const BASE_RADIUS := 40.0
const KNOB_RADIUS := 16.0
const MAX_TRAVEL := 21.0
const DEAD_ZONE := 8.0

var horizontal_axis := 0.0
var _finger_index := -1
var _knob_offset := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event is InputEventScreenTouch:
		if not event.pressed or event.canceled:
			if event.index == _finger_index:
				_release()
				get_viewport().set_input_as_handled()
			return

		var local_touch := make_input_local(event) as InputEventScreenTouch
		if _finger_index == -1 and local_touch.position.length_squared() <= BASE_RADIUS * BASE_RADIUS:
			_finger_index = event.index
			_update_direction(local_touch.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == _finger_index:
		var local_drag := make_input_local(event) as InputEventScreenDrag
		_update_direction(local_drag.position)
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_release()
	elif what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_release()


func _update_direction(touch_offset: Vector2) -> void:
	_knob_offset = touch_offset.limit_length(MAX_TRAVEL)
	horizontal_axis = signf(_knob_offset.x) if absf(_knob_offset.x) > DEAD_ZONE else 0.0
	queue_redraw()


func _release() -> void:
	_finger_index = -1
	_knob_offset = Vector2.ZERO
	horizontal_axis = 0.0
	queue_redraw()


func _draw() -> void:
	var held := _finger_index != -1
	var rim := Color(0.89, 0.85, 0.99, 0.7 if held else 0.42)
	var knob_fill := Color(0.53, 0.45, 0.69, 0.78) if held else Color(0.34, 0.29, 0.48, 0.73)
	draw_circle(Vector2(0, 1), BASE_RADIUS + 1.0, Color(0.10, 0.07, 0.16, 0.29), true, -1.0, true)
	draw_circle(Vector2.ZERO, BASE_RADIUS, Color(0.13, 0.10, 0.20, 0.44), true, -1.0, true)
	draw_arc(Vector2.ZERO, BASE_RADIUS - 0.5, 0.0, TAU, 64, rim, 1.2, true)
	draw_circle(_knob_offset + Vector2(0, 1), KNOB_RADIUS + 1.0, Color(0.09, 0.06, 0.15, 0.42), true, -1.0, true)
	draw_circle(_knob_offset, KNOB_RADIUS, knob_fill, true, -1.0, true)
	draw_arc(_knob_offset, KNOB_RADIUS - 0.5, 0.0, TAU, 32, rim, 1.0, true)
