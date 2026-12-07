class_name Drip
extends Node3D
## Round 23 (the player likes the rat swimming in the sink, and the plan wants more life in the room): the tap
## drips. Every few seconds a drop falls into the sink, a ring spreads on the water and fades, and a soft plink.

var surface_y := 0.0
var _cd := 1.0
var _v := 0.0
var _drop: MeshInstance3D
var _mat: StandardMaterial3D


func setup(surface: float) -> void:
	surface_y = surface
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.78, 0.88, 1.0, 0.75)
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.roughness = 0.05
	_drop = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.0045
	sm.height = 0.011
	sm.radial_segments = 8
	sm.rings = 4
	_drop.mesh = sm
	_drop.material_override = _mat
	_drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_drop.visible = false
	add_child(_drop)
	_cd = randf_range(0.5, 2.5)


func _process(dt: float) -> void:
	if _drop == null:
		return
	if not _drop.visible:
		_cd -= dt
		if _cd <= 0.0:
			_cd = randf_range(2.2, 3.6)
			_v = 0.0
			_drop.position = Vector3.ZERO
			_drop.visible = true
		return
	_v += 9.8 * dt
	_drop.position.y -= _v * dt
	if _drop.global_position.y <= surface_y:
		_drop.visible = false
		_ring()
		Sfx.play("splash", _drop.global_position, -26.0, 2.4)


func _ring() -> void:
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.9
	tm.outer_radius = 1.0
	tm.rings = 24
	tm.ring_segments = 3
	ring.mesh = tm
	var mat := _mat.duplicate() as StandardMaterial3D
	mat.albedo_color = Color(0.85, 0.92, 1.0, 0.55)
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	ring.global_position = Vector3(global_position.x, surface_y + 0.002, global_position.z)
	ring.scale = Vector3(0.006, 0.0015, 0.006)
	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(0.07, 0.0015, 0.07), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(mat, "albedo_color:a", 0.0, 1.0)
	tw.chain().tween_callback(ring.queue_free)
