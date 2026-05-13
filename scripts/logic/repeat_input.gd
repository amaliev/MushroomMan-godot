class_name RepeatInput

var initial_delay: float
var repeat_interval: float

var _held_action: String = ""
var _timer: float = 0.0
var _repeating: bool = false

func _init(initial: float = 0.4, interval: float = 0.08) -> void:
	initial_delay = initial
	repeat_interval = interval

func update_and_should_fire(delta, action):
	if action == "":
		_held_action = ""
		_timer = 0.0
		_repeating = false
		return false

	if action != _held_action:
		_held_action = action
		_timer = 0.0
		_repeating = false
		return true

	_timer += delta

	if not _repeating and _timer >= initial_delay:
		_repeating = true
		_timer = 0.0
		return true

	if _repeating and _timer >= repeat_interval:
		_timer -= repeat_interval
		return true

	return false
