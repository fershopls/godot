extends Object
class_name Buffer

"""
# Jump buffer example
var bfloor = Buffer.new()
var bjump = Buffer.new()
# ...
if is_on_floor(): bfloor.queue()
if Input.is_action_just_pressed("jump"):
	if bfloor.is_queued(): jump()
	else: bjump.queue()
if is_on_floor() and bjump.is_queued():
	jump()

# Firerate example:
var _buffer = Buffer.new(400)
if not _buffer.is_queued():
	_buffer.queue()
	# attack()
"""

var wait_time: float
var queued_at: int

func _init(wait_time: float = 0.06):
	self.wait_time = float(wait_time)

func queue(wait_time = null):
	if wait_time: self.wait_time = float(wait_time)
	queued_at = _now()

func is_queued():
	return _now() - queued_at <= wait_time * 1000.0

func is_stopped():
	return not is_queued()

func is_queueable(wait_time = null):
	if is_stopped():
		queue(wait_time)
		return true
	return false

func clear():
	queued_at = 0

func _now():
	return Time.get_ticks_msec()
