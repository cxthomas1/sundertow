class_name FxCel
extends MeshInstance3D
## One pooled effect drawing in the world. The picture changes every `hold` ticks, the place moves on every tick.

var frames: Array = []; var hold := 2; var age := 0; var delay := 0; var loop := false; var life := 0; var busy := false
var at := Vector2.ZERO; var vel := Vector2.ZERO; var drag := 1.0; var grav := 0.0
var rot := 0.0; var spin := 0.0; var s0 := 1.0; var s1 := 1.0; var flip := 1.0; var z := 0.0
var follow = null                   # a SimFighter or SimArticle: at is then an offset from it
var pin := Callable()               # returns the position in u, wins over follow
var stretch := Vector2.ONE; var tag := ""; var floor_y := -1e9
var last := 0                       # a loop ends after this many ticks, 0 = when somebody stops it
var _shown := -1

func start(book: Array, mat: Material, order: int) -> void:
	frames = book; material_override = mat; delay = 0; loop = false; last = 0; at = Vector2.ZERO; vel = Vector2.ZERO; drag = 1.0; grav = 0.0; rot = 0.0; spin = 0.0; s0 = 1.0; s1 = 1.0; flip = 1.0; z = 0.0; follow = null; pin = Callable(); stretch = Vector2.ONE; tag = ""; floor_y = -1e9; hold = 2; sorting_offset = order * 20.0; age = -1; _shown = -1; busy = true; life = 0; visible = false

func stop() -> void: busy = false; visible = false; follow = null; pin = Callable(); tag = ""

## One 60 Hz step. Effects never freeze: they run through hit-stop.
func step() -> void:
	if not busy: return
	life = frames.size() * hold
	if delay > 0: delay -= 1; visible = false; return
	age += 1
	if (age >= life and not loop) or (loop and last > 0 and age >= last): stop(); return
	at += vel; vel *= drag; vel.y -= grav; rot += spin
	if at.y < floor_y: at.y = floor_y; vel.y *= -0.45; vel.x *= 0.7; spin *= 0.6
	_draw()

func _draw() -> void:
	var i := int(age / float(hold)); i = i % frames.size() if loop else mini(i, frames.size() - 1)
	if i != _shown: mesh = frames[i]; _shown = i
	visible = delay == 0 and mesh != null
	var p := at
	if pin.is_valid(): p = (pin.call() as Vector2) + at
	elif follow != null: p = (follow.pos as Vector2) + at
	var k := lerpf(s0, s1, FxPen.out(float(age) / maxf(1.0, last if loop and last > 0 else life))) * 0.1
	transform = Transform3D(Basis(Vector3.BACK, rot) * Basis.from_scale(Vector3(k * stretch.x, k * flip * stretch.y, 0.1)), Vector3(p.x * 0.1, p.y * 0.1, z))
