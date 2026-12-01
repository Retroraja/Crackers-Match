# 26 Nov: a soft list scroll (Daily sheet, Areas, Trophy Room). Godot's own scroll jumped and flung too hard on the
# phone. This one follows the finger 1:1, then glides and slows down smoothly; 1 Dec: longer glide, stronger flick,
# soft rubber-band bounce at the ends. A drag never counts as a tap on the button under the finger (SoftScroll.block_until, checked by tap()).
# The first child is the moving content; set content height with set_height().
extends Control
class_name SoftScroll

static var block_until := 0
var content_h := 0.0
var _down := false
var _drag := false
var _y0 := 0.0
var _p0 := 0.0
var _vel := 0.0
var _last_y := 0.0
var _last_t := 0

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_PASS

func content() -> Control:
	return get_child(0) as Control if get_child_count() > 0 else null

func set_height(h: float) -> void:
	content_h = h
	_clamp()

func reset() -> void:
	_vel = 0.0
	if content():
		content().position.y = 0.0

func _min_y() -> float:
	return minf(0.0, size.y - content_h)

func _clamp() -> void:
	var c := content()
	if c:
		c.position.y = clampf(c.position.y, _min_y(), 0.0)

func _local_y(p: Vector2) -> float:
	return (get_global_transform_with_canvas().affine_inverse() * p).y

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or content() == null:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var lp: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
			if Rect2(Vector2.ZERO, size).has_point(lp):
				_down = true
				_drag = false
				_vel = 0.0
				_y0 = lp.y
				_p0 = content().position.y
				_last_y = lp.y
				_last_t = Time.get_ticks_msec()
		elif _down:
			_down = false
			if _drag:
				block_until = Time.get_ticks_msec() + 120
				# finger held still before letting go: no throw
				if Time.get_ticks_msec() - _last_t > 70:
					_vel = 0.0
				# 1 Dec: stronger flick (up to 3600 px/s), it glides longer (see _process)
				_vel = clampf(_vel * 1.15, -3600.0, 3600.0)
	elif e is InputEventMouseMotion and _down:
		var y: float = _local_y(e.position)
		if not _drag and absf(y - _y0) > 9.0:
			_drag = true
			_y0 = y
			_p0 = content().position.y
		if _drag:
			# 1 Dec: past the ends the list moves at a third of the finger (rubber band)
			var want := _p0 + (y - _y0)
			var lo := _min_y()
			if want > 0.0:
				want = want / 3.0
			elif want < lo:
				want = lo + (want - lo) / 3.0
			content().position.y = want
			var t := Time.get_ticks_msec()
			var dt := maxf(1.0, float(t - _last_t)) / 1000.0
			_vel = lerpf(_vel, (y - _last_y) / dt, 0.5)
			_last_y = y
			_last_t = t

func _process(dt: float) -> void:
	var c := content()
	if _down or c == null:
		return
	var lo := _min_y()
	var y := c.position.y
	var out := 0.0
	if y > 0.0:
		out = y
	elif y < lo:
		out = y - lo
	if out != 0.0:
		# past an end: the glide brakes hard, then the list springs back softly
		_vel *= exp(-18.0 * dt)
		if absf(_vel) < 40.0:
			_vel = 0.0
			c.position.y = y - out * (1.0 - exp(-12.0 * dt))
			if absf(c.position.y - (0.0 if out > 0.0 else lo)) < 0.5:
				c.position.y = 0.0 if out > 0.0 else lo
			return
	if absf(_vel) < 6.0:
		_vel = 0.0
		return
	c.position.y += _vel * dt
	# 1 Dec: longer, smoother glide (was exp(-5))
	_vel *= exp(-2.6 * dt)
	# never more than 90 px past an end
	c.position.y = clampf(c.position.y, lo - 90.0, 90.0)
