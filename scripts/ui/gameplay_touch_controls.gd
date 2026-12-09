extends Control
class_name GameplayTouchControls

const JOYSTICK = preload("res://scripts/ui/gameplay_joystick.gd")
const ACTION_HIT_SIZE := Vector2(56, 54)
const ACTION_RADIUS := 24.0
const ACTION_ICON_SIZE := Vector2(28, 28)
const MASK_SIZE := Vector2(42, 37)
const BACK_SIZE := Vector2(35, 35)
const SIDE_MARGIN := 16.0
const BOTTOM_MARGIN := 17.0
const GAP := 7.0
const ICON := Color(0.98, 0.96, 1.0, 0.85)
const ICON_OUTLINE := Color(0.10, 0.08, 0.16, 0.85)
const BUTTON_TINT := Color(0.91, 0.88, 1.0)
const TOUCH_GLYPHS = preload("res://assets/sprites/ui/ingame_ui/touch_glyphs.png")
const MATTE_GLYPHS = preload("res://assets/sprites/ui/ingame_ui/mobile_action_matte.svg")
const JUMP_GLYPH := Rect2(0, 0, 48, 48)
const DASH_GLYPH := Rect2(48, 0, 48, 48)
const BACK_GLYPH := Rect2(48, 48, 48, 48)
const GLYPH_OUTLINE := Color(0.14, 0.10, 0.20, 0.74)
const OUTLINE_OFFSETS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
const RED_MASK = preload("res://assets/sprites/items/mask_red.png")
const BLUE_MASK = preload("res://assets/sprites/items/mask_blue.png")

var joystick: JOYSTICK
var jump_button: TouchScreenButton
var dash_button: TouchScreenButton
var mask_up_button: TouchScreenButton
var mask_down_button: TouchScreenButton
var back_button: TouchScreenButton

var mask_up_color := Color.WHITE
var mask_down_color := Color.WHITE
var dash_tutorial_active := false


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	if not visible:
		return

	joystick = JOYSTICK.new()
	joystick.name = "MovementJoystick"
	add_child(joystick)
	jump_button = _add_touch_button(&"jump", ACTION_HIT_SIZE)
	dash_button = _add_touch_button(&"dash", ACTION_HIT_SIZE)
	mask_up_button = _add_touch_button(&"mask_scroll_up", MASK_SIZE)
	mask_down_button = _add_touch_button(&"mask_scroll_down", MASK_SIZE)
	back_button = _add_touch_button(&"pause", BACK_SIZE)
	resized.connect(_layout_buttons)
	_layout_buttons()


func set_dash_state(unlocked: bool, tutorial_active: bool) -> void:
	if not visible:
		return

	dash_tutorial_active = tutorial_active
	joystick.visible = not tutorial_active
	jump_button.visible = not tutorial_active
	back_button.visible = not tutorial_active
	dash_button.visible = unlocked
	if tutorial_active:
		mask_up_button.hide()
		mask_down_button.hide()
	queue_redraw()


func set_mask_buttons(show_up: bool, show_down: bool, up_color: Color, down_color: Color) -> void:
	if not visible:
		return
	if mask_up_button.visible == show_up and mask_down_button.visible == show_down \
			and mask_up_color == up_color and mask_down_color == down_color:
		return

	mask_up_button.visible = show_up
	mask_down_button.visible = show_down
	mask_up_color = up_color
	mask_down_color = down_color
	queue_redraw()


func get_movement_axis() -> float:
	return joystick.horizontal_axis if joystick else 0.0


func _add_touch_button(action: StringName, hit_size: Vector2) -> TouchScreenButton:
	var button := TouchScreenButton.new()
	var hit_area := RectangleShape2D.new()
	hit_area.size = hit_size
	button.action = action
	button.shape = hit_area
	button.pressed.connect(queue_redraw)
	button.released.connect(queue_redraw)
	add_child(button)
	return button


func _layout_buttons() -> void:
	var bottom := size.y - BOTTOM_MARGIN
	joystick.position = Vector2(SIDE_MARGIN + JOYSTICK.BASE_RADIUS, bottom - JOYSTICK.BASE_RADIUS)
	jump_button.position = Vector2(size.x - SIDE_MARGIN - ACTION_HIT_SIZE.x * 0.5, bottom - ACTION_HIT_SIZE.y * 0.5)
	dash_button.position = jump_button.position - Vector2(ACTION_HIT_SIZE.x + GAP, 0)
	var mask_y := bottom - ACTION_HIT_SIZE.y - GAP - MASK_SIZE.y * 0.5
	mask_up_button.position = Vector2(dash_button.position.x, mask_y)
	mask_down_button.position = Vector2(jump_button.position.x, mask_y)
	back_button.position = Vector2(size.x - SIDE_MARGIN - BACK_SIZE.x * 0.5, 9.0 + BACK_SIZE.y * 0.5)
	queue_redraw()


func _draw() -> void:
	if jump_button == null:
		return

	if jump_button.visible:
		_draw_matte_action(jump_button, JUMP_GLYPH)
	if dash_button.visible:
		_draw_matte_action(dash_button, DASH_GLYPH, dash_tutorial_active)
	if mask_up_button.visible:
		_draw_mask_icon(mask_up_button, mask_up_color)
	if mask_down_button.visible:
		_draw_mask_icon(mask_down_button, mask_down_color)
	if back_button.visible:
		_draw_button_surface(back_button, 12.0)
		_draw_action_icon(back_button, BACK_GLYPH, 17.0)


func _draw_matte_action(button: TouchScreenButton, region: Rect2, highlight: bool = false) -> void:
	var center := button.position.round()
	var active := button.is_pressed() or highlight
	var fill := Color(0.125, 0.102, 0.169, 0.78 if active else 0.65)
	var rim := Color(0.60, 0.55, 0.67, 0.80 if active else 0.55)
	draw_circle(center, ACTION_RADIUS, fill, true, -1.0, true)
	draw_arc(center, ACTION_RADIUS - 0.5, 0.0, TAU, 40, rim, 1.0, true)
	if highlight:
		draw_arc(center, ACTION_RADIUS + 3.0, 0.0, TAU, 40, Color(0.83, 0.91, 0.94, 0.85), 1.2, true)

	var bounds := Rect2(center - ACTION_ICON_SIZE * 0.5, ACTION_ICON_SIZE)
	draw_texture_rect_region(MATTE_GLYPHS, bounds, region)


func _draw_button_surface(button: TouchScreenButton, radius: float, tint: Color = BUTTON_TINT, highlight: bool = false) -> void:
	var center := button.position.round()
	var active := button.is_pressed() or highlight
	var fill := Color(0.13, 0.10, 0.20, 0.49)
	var rim := Color(tint, 0.56)
	if active:
		fill = Color(0.24, 0.20, 0.35, 0.76)
		rim = Color(tint, 0.96)

	draw_circle(center + Vector2(0, 1), radius + 1.0, Color(0.10, 0.07, 0.16, 0.31), true, -1.0, true)
	draw_circle(center, radius, fill, true, -1.0, true)
	draw_arc(center, radius - 0.5, 0.0, TAU, 40, rim, 1.4 if active else 1.0, true)
	if highlight:
		draw_arc(center, radius + 3.0, 0.0, TAU, 40, Color(tint, 0.62), 1.0, true)


func _draw_action_icon(button: TouchScreenButton, region: Rect2, extent: float, highlight: bool = false) -> void:
	var icon_size := Vector2(extent, extent)
	var opacity := 1.0 if button.is_pressed() or highlight else 0.91
	var rect := Rect2(_icon_position(button) - icon_size * 0.5, icon_size)
	for offset: Vector2 in OUTLINE_OFFSETS:
		draw_texture_rect_region(TOUCH_GLYPHS, Rect2(rect.position + offset, icon_size), region, GLYPH_OUTLINE)
	draw_texture_rect_region(TOUCH_GLYPHS, rect, region, Color(1, 1, 1, opacity))


func _draw_mask_icon(button: TouchScreenButton, target_color: Color) -> void:
	var center := _icon_position(button)
	var accent := BUTTON_TINT
	if target_color == Color.CRIMSON:
		accent = Color(1.0, 0.63, 0.65)
	elif target_color == Color.ROYAL_BLUE:
		accent = Color(0.69, 0.77, 1.0)
	_draw_button_surface(button, 16.0, accent)

	if target_color == Color.WHITE:
		draw_set_transform(center)
		draw_rect(Rect2(-9, -5, 18, 10), ICON_OUTLINE)
		draw_rect(Rect2(-7, -3, 14, 6), _icon_color(button))
		draw_rect(Rect2(-5, -1, 3, 2), ICON_OUTLINE)
		draw_rect(Rect2(2, -1, 3, 2), ICON_OUTLINE)
		draw_set_transform(Vector2.ZERO)
		return

	var texture := RED_MASK if target_color == Color.CRIMSON else BLUE_MASK
	var opacity := 1.0 if button.is_pressed() else 0.91
	var extent := 31.0 if texture == RED_MASK else 22.0
	var icon_size := Vector2(extent, extent)
	draw_texture_rect(texture, Rect2(center - icon_size * 0.5, icon_size), false, Color(1, 1, 1, opacity))


func _icon_position(button: TouchScreenButton) -> Vector2:
	return button.position.round() + Vector2(0, 2 if button.is_pressed() else 0)


func _icon_color(button: TouchScreenButton) -> Color:
	return Color.WHITE if button.is_pressed() else ICON
