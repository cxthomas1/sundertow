class_name PictureSize
extends RefCounted
## How large the 3D picture is calculated, as a share of the screen's own points. Words and menus always stay sharp.
## Fed once a second during a match with the pictures per second. When they stay too few, the picture gets one step smaller. When that does not help, something else holds the device up
## (a phone that saves power shows only 30), so the step is taken back and it stays as it is.

const STEPS := [1.0, 0.8, 0.65, 0.5]
const ENOUGH := 52.0                     # pictures a second
const PATIENCE := 3                      # so many slow seconds in a row before it changes something
const GAIN := 1.08                       # a smaller picture has to be this much faster, or it was for nothing

var step := 0
var settled := false                     # tried, did not help: leave it alone
var _slow := 0; var _before := 0.0; var _look := 0; var _best := 0.0

func _init(first := 0) -> void: step = clampi(first, 0, STEPS.size() - 1)
func share() -> float: return STEPS[step]
## Another screen: what was counted so far says nothing any more.
func rest() -> void: _slow = 0; _look = 0
## One more second. True: step has changed.
func feed(fps: float) -> bool:
	if settled: return false
	if _look > 0:                        # the size has just changed: does it help?
		_look -= 1; _best = maxf(_best, fps)
		if _look > 0 or _best >= _before * GAIN or _best >= ENOUGH: return false
		step -= 1; settled = true; return true
	_slow = _slow + 1 if fps < ENOUGH else maxi(0, _slow - 1)
	if _slow < PATIENCE or step >= STEPS.size() - 1: return false
	_before = fps; _best = 0.0; _look = PATIENCE; _slow = 0; step += 1; return true
