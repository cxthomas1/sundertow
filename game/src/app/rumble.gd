class_name Rumble
extends RefCounted
## Vibration: the motors of a gamepad, or the phone in the hand where its browser offers that (Safari on the iPhone does not). Everything goes through play().

static var on := true
static var last := []                    # [device, milliseconds] of the last one, for tests
static var _phone := -1                  # 1 = this device can vibrate

static func phone() -> bool:
	if _phone < 0: _phone = int(OS.has_feature("mobile") or (OS.has_feature("web") and bool(JavaScriptBridge.eval("typeof navigator.vibrate === 'function' && matchMedia('(pointer: coarse)').matches", true))))
	return _phone == 1
## Is there anything here that could vibrate? If not, the option is not shown.
static func possible() -> bool: return phone() or not Input.get_connected_joypads().is_empty() or not OS.has_feature("web")

## power 0..1, ms = how long
static func play(dev: String, power: float, ms: int) -> void:
	if not on or power <= 0.0: return
	last = [dev, ms]
	if dev.begins_with("pad"): Input.start_joy_vibration(int(dev.substr(3)), clampf(power, 0.0, 1.0), clampf(power * power, 0.0, 1.0), ms / 1000.0)
	elif dev == "touch" and phone(): Input.vibrate_handheld(ms)

## What a player feels of one event of the simulation. i = his fighter.
static func event(dev: String, e: Dictionary, i: int) -> void:
	match String(e.type):
		"hit":
			var lv := clampi(int(e.get("level", 0)), 0, 3)
			if e.victim == i: play(dev, [0.35, 0.55, 0.8, 1.0][lv], [40, 70, 110, 170][lv])
			elif e.attacker == i and lv >= 1: play(dev, [0.0, 0.2, 0.4, 0.6][lv], [0, 20, 35, 60][lv])
		"block", "parry": if e.victim == i: play(dev, 0.3, 30)
		"ko": if e.victim == i: play(dev, 1.0, 320)
