class_name Moonlight
extends RefCounted
## Round 23 (the player likes "the shadows moving from the window" and "the dust in the moonlight"; the plan makes
## them part of the play): in the patch of moonlight the window throws into the room the cat sees her from afar,
## and the shadows of the leaves and the curtains drifting through it hide her. moon_patch.gdshader draws the
## patch; this works out the same sums for the rules, so what the player sees is what the cat sees: one leaf-noise
## image both read, one clock (the sky's, window_sky.gd), one sway for the curtains (curtain.gdshader).

const CURTAIN := 0.16  # how much of the glass each curtain covers at rest, as a share of its width
const PHASE_L := 0.4
const PHASE_R := 2.1

static var _img: Image = null
static var _tex: ImageTexture = null


static func noise_image() -> Image:
	if _img == null:
		var fn := FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_VALUE
		fn.fractal_type = FastNoiseLite.FRACTAL_NONE
		fn.seed = 23
		fn.frequency = 8.0 / 64.0  # 8 blobs across the tile, as the old shader noise had per unit
		_img = fn.get_seamless_image(64, 64)
		_img.convert(Image.FORMAT_L8)
	return _img


static func texture() -> ImageTexture:
	if _tex == null:
		_tex = ImageTexture.create_from_image(noise_image())
	return _tex


## The curtains' sway, as in both shaders.
static func sway(t: float, ph: float) -> float:
	return sin(t * 0.8 + ph) * 0.35 + sin(t * 2.3 + ph * 2.0) * 0.1


## x: how much moonlight falls on p (0…1); y: how deep inside the patch it lies in the shadow of the leaves, the
## window's cross or a curtain (0…1). m: the window, as Game.moon_patch holds it.
static func light_at(p: Vector3, m: Dictionary, t: float, wind: float, cloud: float) -> Vector2:
	var sdir: Vector3 = m.sdir
	if absf(sdir.z) < 0.001:
		return Vector2.ZERO
	var back := (p.z - float(m.wall_z)) / sdir.z
	if back < 0.0:
		return Vector2.ZERO
	var q := p - sdir * back
	var uv := (Vector2(q.x, q.y) - (m.win_min as Vector2)) / (m.win_size as Vector2)
	if uv.x < 0.0 or uv.x > 1.0 or uv.y < 0.0 or uv.y > 1.0:
		return Vector2.ZERO
	var edge := _ss(0.0, 0.05, uv.x) * _ss(1.0, 0.95, uv.x) * _ss(0.0, 0.05, uv.y) * _ss(1.0, 0.95, uv.y)
	var bars := maxf(1.0 - _ss(0.012, 0.03, absf(uv.x - 0.5)), 1.0 - _ss(0.012, 0.03, absf(uv.y - 0.5)))
	var sw := Vector2(sin(t * 0.7) * 0.07 + sin(t * 1.9) * 0.025, sin(t * 0.55 + 1.3) * 0.035) * wind * 2.2
	var pp := uv * Vector2(3.2, 3.0) + sw + Vector2(sin(t * 4.7 + uv.y * 9.0), cos(t * 5.1 + uv.x * 7.0)) * 0.012 * wind
	var n := _sample(pp * 1.7 / 8.0) * 0.6 + _sample((pp * 4.3 + Vector2(3.1, 3.1)) / 8.0) * 0.4
	var crown := _ss(0.2, 0.8, uv.y) * (0.55 + 0.45 * _ss(0.1, 0.9, uv.x))
	var leaves := _ss(0.42, 0.62, n) * crown
	var c := float(m.get("curtain", 0.0))
	var drape := 0.0
	if c > 0.0:
		var cl := c * (1.0 + sway(t, PHASE_L) * wind)
		var cr := c * (1.0 + sway(t, PHASE_R) * wind)
		drape = maxf(1.0 - _ss(cl - 0.03, cl + 0.03, uv.x), _ss(1.0 - cr - 0.03, 1.0 - cr + 0.03, uv.x))
	var k := _ss(0.05, 0.6, maxf(maxf(leaves * 0.9, bars * 0.75), drape))
	return Vector2(edge * cloud * (1.0 - k), edge * k)


static func _ss(e0: float, e1: float, x: float) -> float:
	var u := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)


## The leaf image as the GPU reads it: bilinear, repeating, texel centres at (i + 0.5) / size.
static func _sample(uv: Vector2) -> float:
	var img := noise_image()
	var w := img.get_width()
	var h := img.get_height()
	var x := uv.x * w - 0.5
	var y := uv.y * h - 0.5
	var x0 := floori(x)
	var y0 := floori(y)
	var fx := x - x0
	var fy := y - y0
	var a := img.get_pixel(posmod(x0, w), posmod(y0, h)).r
	var b := img.get_pixel(posmod(x0 + 1, w), posmod(y0, h)).r
	var c := img.get_pixel(posmod(x0, w), posmod(y0 + 1, h)).r
	var d := img.get_pixel(posmod(x0 + 1, w), posmod(y0 + 1, h)).r
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)
