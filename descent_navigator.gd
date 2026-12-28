extends Control
class_name DescentNavigator

const PANEL_COLOR := Color(0.012, 0.028, 0.04, 0.9)
const BORDER_COLOR := Color(0.16, 0.38, 0.43, 0.94)
const TEXT_COLOR := Color(0.82, 0.9, 0.9, 1.0)
const MUTED_COLOR := Color(0.39, 0.57, 0.6, 1.0)
const CYAN_COLOR := Color(0.11, 0.86, 0.9, 1.0)
const AMBER_COLOR := Color(1.0, 0.61, 0.2, 1.0)
const DANGER_COLOR := Color(0.98, 0.25, 0.18, 1.0)
const PANEL_SIZE := Vector2(340.0, 194.0)
const SAFE_VIEW_INSET := 26.0

var _mode := "hidden"
var _tracking_camera: Camera3D
var _tracking_target_position := Vector3.ZERO
var _tracking_safe_position := Vector3.ZERO
var _threat_name := ""
var _range_km := 0.0
var _time_to_contact := 0.0
var _threat_offset := Vector2.ZERO
var _safe_offset := Vector2.ZERO
var _evade_direction := ""
var _contact_active := false
var _course := Vector2.ZERO
var _landing_choice := -1
var _landing_outcome := ""
var _time_to_landing := 0.0
var _combat_target_name := ""
var _combat_weapon_ready := false
var _combat_target_hit := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func show_flight(camera: Camera3D) -> void:
	_mode = "flight"
	_tracking_camera = camera
	visible = true
	queue_redraw()


func show_threat(
	camera: Camera3D,
	tracked_position: Vector3,
	safe_position: Vector3,
	threat_name: String,
	range_km: float,
	time_to_contact: float,
	threat_offset: Vector2,
	safe_offset: Vector2,
	evade_direction: String,
	contact_active: bool
) -> void:
	_mode = "threat"
	_tracking_camera = camera
	_tracking_target_position = tracked_position
	_tracking_safe_position = safe_position
	_threat_name = threat_name
	_range_km = range_km
	_time_to_contact = time_to_contact
	_threat_offset = threat_offset
	_safe_offset = safe_offset
	_evade_direction = evade_direction
	_contact_active = contact_active
	visible = true
	queue_redraw()


func show_landing(
	camera: Camera3D,
	tracked_position: Vector3,
	lane_position: Vector3,
	course: Vector2,
	corridor_choice: int,
	landing_outcome: String,
	range_km: float,
	time_to_landing: float
) -> void:
	_mode = "landing"
	_tracking_camera = camera
	_tracking_target_position = tracked_position
	_tracking_safe_position = lane_position
	_course = course
	_landing_choice = corridor_choice
	_landing_outcome = landing_outcome
	_range_km = range_km
	_time_to_landing = time_to_landing
	visible = true
	queue_redraw()


func show_combat(
	camera: Camera3D,
	tracked_position: Vector3,
	target_name: String,
	range_km: float,
	time_to_contact: float,
	weapon_ready: bool,
	target_hit: bool
) -> void:
	_mode = "combat"
	_tracking_camera = camera
	_tracking_target_position = tracked_position
	_combat_target_name = target_name
	_range_km = range_km
	_time_to_contact = time_to_contact
	_combat_weapon_ready = weapon_ready
	_combat_target_hit = target_hit
	visible = true
	queue_redraw()


func hide_navigation() -> void:
	_mode = "hidden"
	_tracking_camera = null
	visible = false


func _draw() -> void:
	if _mode == "hidden":
		return
	_draw_center_reticle()
	if _mode == "flight":
		return
	var panel := _panel_rect()
	draw_rect(panel, PANEL_COLOR, true)
	draw_rect(panel, BORDER_COLOR, false, 1.4)
	if _mode == "combat":
		_draw_world_marker(_tracking_target_position, DANGER_COLOR, _combat_target_name, false)
		_draw_combat(panel.position)
	elif _mode == "threat":
		_draw_tracking_markers()
		_draw_threat(panel.position)
	else:
		_draw_tracking_markers()
		_draw_landing(panel.position)


func _draw_combat(origin: Vector2) -> void:
	_draw_text(origin, Vector2(13.0, 24.0), "INTERCEPT  //  %s" % _combat_target_name, DANGER_COLOR, 17)
	_draw_text(origin, Vector2(13.0, 47.0), "RANGE %05.1f KM   T - %04.1f S" % [_range_km, _time_to_contact], TEXT_COLOR, 14)
	var status := "TARGET DESTROYED" if _combat_target_hit else ("FIRE READY  //  F" if _combat_weapon_ready else "WEAPON CYCLING")
	_draw_text(origin, Vector2(151.0, 137.0), status, CYAN_COLOR if _combat_target_hit or _combat_weapon_ready else AMBER_COLOR, 15)
	_draw_text(origin, Vector2(151.0, 163.0), "LEAD THE CROSSING  /  CENTER RETICLE", MUTED_COLOR, 11)


func _draw_threat(origin: Vector2) -> void:
	var countdown := "IN FIELD" if _contact_active else "T - %04.1f S" % _time_to_contact
	_draw_text(origin, Vector2(13.0, 24.0), "DIVE SOLUTION  //  %s" % _threat_name, CYAN_COLOR, 17)
	_draw_text(origin, Vector2(13.0, 47.0), "RANGE %05.1f KM   %s" % [_range_km, countdown], TEXT_COLOR, 14)

	var center := origin + Vector2(78.0, 129.0)
	_draw_radar_grid(center)
	var threat_point := _radar_point(center, _threat_offset)
	var safe_point := _radar_point(center, _safe_offset)
	draw_line(center, threat_point, DANGER_COLOR, 1.5)
	draw_line(center, safe_point, CYAN_COLOR, 2.2)
	draw_line(threat_point, safe_point, MUTED_COLOR, 1.0)
	draw_circle(center, 4.0, TEXT_COLOR)
	draw_circle(safe_point, 5.2, CYAN_COLOR, false, 2.0)
	_draw_diamond(threat_point, DANGER_COLOR)

	_draw_text(origin, Vector2(151.0, 91.0), "TARGET", MUTED_COLOR, 13)
	_draw_text(origin, Vector2(151.0, 111.0), _threat_name, TEXT_COLOR, 15)
	_draw_text(origin, Vector2(151.0, 140.0), "EVADE  " + _evade_direction, CYAN_COLOR, 15)
	_draw_text(origin, Vector2(151.0, 163.0), "CENTER = YOU  /  RING = CLEAR", MUTED_COLOR, 11)


func _draw_landing(origin: Vector2) -> void:
	var countdown := "TOUCHDOWN" if _landing_outcome != "" else "T - %04.1f S" % _time_to_landing
	_draw_text(origin, Vector2(13.0, 24.0), "LANDING SOLUTION  //  Veyra", CYAN_COLOR, 17)
	_draw_text(origin, Vector2(13.0, 47.0), "PAD RANGE %05.1f KM   %s" % [_range_km, countdown], TEXT_COLOR, 14)

	var center := origin + Vector2(78.0, 129.0)
	_draw_radar_grid(center)
	var blue_lane := center + Vector2(-25.0, 0.0)
	var amber_lane := center + Vector2(25.0, 0.0)
	var player := _radar_point(center, _course)
	draw_line(blue_lane, amber_lane, MUTED_COLOR, 1.0)
	draw_circle(blue_lane, 6.0, CYAN_COLOR, false, 2.0)
	draw_circle(amber_lane, 6.0, AMBER_COLOR, false, 2.0)
	var destination := amber_lane if _landing_choice > 0 else blue_lane
	draw_line(player, destination, CYAN_COLOR if _landing_choice <= 0 else AMBER_COLOR, 2.0)
	draw_circle(player, 4.0, TEXT_COLOR)
	_draw_text(origin, Vector2(151.0, 92.0), "BLUE  /  CLEAN", CYAN_COLOR, 14)
	_draw_text(origin, Vector2(151.0, 116.0), "AMBER  /  HARD", AMBER_COLOR, 14)
	var course_text := "SELECT LANE  //  A OR D" if _time_to_landing > 30.0 else "COMMIT  //  " + ("AMBER" if _landing_choice > 0 else "BLUE")
	if _landing_outcome != "":
		course_text = "TOUCHDOWN  //  " + _landing_outcome
	_draw_text(origin, Vector2(151.0, 150.0), course_text, TEXT_COLOR, 13)


func _draw_center_reticle() -> void:
	var center := size * 0.5
	draw_arc(center, 7.0, 0.0, TAU, 24, Color(CYAN_COLOR, 0.72), 1.0, true)
	draw_line(center + Vector2(-15.0, 0.0), center + Vector2(-9.0, 0.0), TEXT_COLOR, 1.0)
	draw_line(center + Vector2(9.0, 0.0), center + Vector2(15.0, 0.0), TEXT_COLOR, 1.0)
	draw_line(center + Vector2(0.0, -15.0), center + Vector2(0.0, -9.0), TEXT_COLOR, 1.0)
	draw_line(center + Vector2(0.0, 9.0), center + Vector2(0.0, 15.0), TEXT_COLOR, 1.0)


func _draw_tracking_markers() -> void:
	if _tracking_camera == null:
		return
	var is_landing := _mode == "landing"
	var target_color := CYAN_COLOR if is_landing else DANGER_COLOR
	var target_label := "LANDING DECK" if is_landing else _threat_name
	_draw_world_marker(_tracking_target_position, target_color, target_label, false)
	var safe_label := "SELECTED LANE" if is_landing else "CLEAR COURSE"
	_draw_world_marker(_tracking_safe_position, CYAN_COLOR, safe_label, true)


func _draw_world_marker(world_position: Vector3, color: Color, label: String, is_course: bool) -> void:
	var marker := _project_world_position(world_position)
	var point: Vector2 = marker["position"]
	var on_screen: bool = marker["on_screen"]
	if on_screen:
		draw_arc(point, 13.0 if not is_course else 9.0, 0.0, TAU, 32, color, 1.6, true)
		if is_course:
			draw_line(point + Vector2(-7.0, 0.0), point + Vector2(7.0, 0.0), color, 1.4)
			draw_line(point + Vector2(0.0, -7.0), point + Vector2(0.0, 7.0), color, 1.4)
		else:
			_draw_diamond(point, color)
	else:
		_draw_edge_arrow(point, marker["direction"], color)

	var label_position := Vector2(
		clampf(point.x + 18.0, SAFE_VIEW_INSET, size.x - 190.0),
		clampf(point.y - 11.0, 18.0, size.y - 8.0)
	)
	var text_color := CYAN_COLOR if is_course else TEXT_COLOR
	var text := label if is_course else "%s  //  %05.1f KM" % [label, _range_km]
	draw_line(point, label_position + Vector2(0.0, 4.0), color, 1.0)
	draw_string(ThemeDB.fallback_font, label_position, text, HORIZONTAL_ALIGNMENT_LEFT, 180.0, 13, text_color)


func _draw_edge_arrow(point: Vector2, direction: Vector2, color: Color) -> void:
	var tangent := Vector2(-direction.y, direction.x)
	var points := PackedVector2Array([
		point + direction * 8.0,
		point - direction * 5.0 + tangent * 5.0,
		point - direction * 5.0 - tangent * 5.0
	])
	draw_colored_polygon(points, color)


func _project_world_position(world_position: Vector3) -> Dictionary:
	var center := size * 0.5
	if _tracking_camera == null or size.x <= 0.0 or size.y <= 0.0:
		return {"position": center, "direction": Vector2.UP, "on_screen": false}
	var projected := _tracking_camera.unproject_position(world_position)
	var behind := _tracking_camera.is_position_behind(world_position)
	var view_bounds := Rect2(
		Vector2(SAFE_VIEW_INSET, SAFE_VIEW_INSET),
		Vector2(maxf(size.x - SAFE_VIEW_INSET * 2.0, 1.0), maxf(size.y - SAFE_VIEW_INSET * 2.0, 1.0))
	)
	if not behind and view_bounds.has_point(projected):
		return {"position": projected, "direction": Vector2.ZERO, "on_screen": true}
	var direction := projected - center
	if behind:
		direction = -direction
	if direction.length_squared() < 0.001:
		direction = Vector2.UP
	direction = direction.normalized()
	var half_bounds := view_bounds.size * 0.5
	var edge_distance := INF
	if absf(direction.x) > 0.001:
		edge_distance = minf(edge_distance, half_bounds.x / absf(direction.x))
	if absf(direction.y) > 0.001:
		edge_distance = minf(edge_distance, half_bounds.y / absf(direction.y))
	return {
		"position": center + direction * edge_distance,
		"direction": direction,
		"on_screen": false
	}


func panel_rect() -> Rect2:
	return Rect2(Vector2(28.0, maxf(size.y - 300.0, 20.0)), PANEL_SIZE)


func _panel_rect() -> Rect2:
	return panel_rect()


func _draw_radar_grid(center: Vector2) -> void:
	draw_circle(center, 42.0, MUTED_COLOR, false, 1.0)
	draw_circle(center, 21.0, Color(MUTED_COLOR.r, MUTED_COLOR.g, MUTED_COLOR.b, 0.38), false, 1.0)
	draw_line(center + Vector2(-46.0, 0.0), center + Vector2(46.0, 0.0), Color(MUTED_COLOR, 0.42), 1.0)
	draw_line(center + Vector2(0.0, -46.0), center + Vector2(0.0, 46.0), Color(MUTED_COLOR, 0.42), 1.0)


func _radar_point(center: Vector2, offset: Vector2) -> Vector2:
	var x := clampf(offset.x, -8.0, 8.0) / 8.0 * 38.0
	var y := -clampf(offset.y, -5.0, 5.0) / 5.0 * 38.0
	return center + Vector2(x, y)


func _draw_diamond(center: Vector2, color: Color) -> void:
	var points := PackedVector2Array([
		center + Vector2(0.0, -6.0),
		center + Vector2(6.0, 0.0),
		center + Vector2(0.0, 6.0),
		center + Vector2(-6.0, 0.0)
	])
	draw_colored_polygon(points, color)


func _draw_text(origin: Vector2, position: Vector2, text: String, color: Color, font_size: int) -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, origin + position, text, HORIZONTAL_ALIGNMENT_LEFT, PANEL_SIZE.x - position.x - 10.0, font_size, color)
