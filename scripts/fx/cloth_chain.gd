class_name ClothChain
extends Line2D
## Selendang/ikat kain sekunder berbasis simulasi Verlet ringan untuk gerak hidup karakter.

@export var anchor_node: Node2D
@export var segment_count: int = 8
@export var segment_length: float = 6.2
@export var gravity: Vector2 = Vector2(0.0, 620.0)
@export var wind_base: Vector2 = Vector2(-145.0, 28.0)
@export var damping: float = 0.88
@export var constraint_iterations: int = 6
@export var cloth_width: float = 9.0
@export var primary_color: Color = Color(0.72, 0.22, 0.18, 0.96)
@export var tip_color: Color = Color(0.38, 0.1, 0.1, 0.85)

var _points: Array[Vector2] = []
var _prev_points: Array[Vector2] = []
var _time: float = 0.0
var _last_anchor_pos: Vector2 = Vector2.ZERO


## Menyiapkan rantai titik Verlet dan tampilan pita kain meruncing.
func _ready() -> void:
	top_level = true
	width = cloth_width
	joint_mode = Line2D.LINE_JOINT_ROUND
	begin_cap_mode = Line2D.LINE_CAP_ROUND
	end_cap_mode = Line2D.LINE_CAP_ROUND
	antialiased = true
	z_index = -1

	var wc: Curve = Curve.new()
	wc.add_point(Vector2(0.0, 0.92))
	wc.add_point(Vector2(0.5, 1.0))
	wc.add_point(Vector2(0.88, 0.62))
	wc.add_point(Vector2(1.0, 0.18))
	width_curve = wc

	var grad: Gradient = Gradient.new()
	grad.set_color(0, primary_color)
	grad.set_color(1, tip_color)
	gradient = grad

	_reset_chain()


## Mensimulasikan fisika selendang (angin desa, inersia gerak, dan batasan panjang segmen).
func _process(delta: float) -> void:
	if anchor_node == null or not is_instance_valid(anchor_node):
		return
	var dt: float = minf(delta, 0.033)
	_time += dt

	var anchor_pos: Vector2 = anchor_node.global_position
	if _points.is_empty() or anchor_pos.distance_squared_to(_last_anchor_pos) > 25000.0:
		_reset_chain()
	_last_anchor_pos = anchor_pos

	# Hembusan angin organik halus agar selendang mengalir ke belakang bawah (tidak mencuat ke atas)
	var gust: float = sin(_time * 2.8) * 38.0 + sin(_time * 6.1) * 18.0
	var wind: Vector2 = wind_base + Vector2(gust, cos(_time * 3.8) * 14.0)

	_points[0] = anchor_pos
	_prev_points[0] = anchor_pos

	for i: int in range(1, _points.size()):
		var cur: Vector2 = _points[i]
		var vel: Vector2 = (cur - _prev_points[i]) * damping
		_prev_points[i] = cur
		var wave_offset: Vector2 = Vector2(0.0, sin(_time * 7.2 - float(i) * 0.65) * 32.0)
		_points[i] = cur + vel + (gravity + wind + wave_offset) * (dt * dt)

	# Relaksasi jarak antar titik agar selendang tidak melar berlebihan
	for _iter: int in range(constraint_iterations):
		_points[0] = anchor_pos
		for i: int in range(1, _points.size()):
			var diff: Vector2 = _points[i] - _points[i - 1]
			var dist: float = diff.length()
			if dist > 0.0001:
				var correction: Vector2 = diff * ((dist - segment_length) / dist)
				if i == 1:
					_points[i] -= correction
				else:
					_points[i - 1] += correction * 0.25
					_points[i] -= correction * 0.75

	clear_points()
	for pt: Vector2 in _points:
		add_point(pt)


## Mengatur arah angin/ekor selendang agar selalu mengalir berlawanan arah hadap karakter.
func set_facing_dir(dir: int) -> void:
	wind_base.x = -float(dir) * absf(wind_base.x)


## Menempatkan ulang seluruh titik rantai ke posisi anchor (dipakai saat spawn/teleport).
func _reset_chain() -> void:
	_points.clear()
	_prev_points.clear()
	var origin: Vector2 = anchor_node.global_position if (anchor_node != null and is_instance_valid(anchor_node)) else global_position
	_last_anchor_pos = origin
	for i: int in range(maxi(2, segment_count)):
		var pt: Vector2 = origin + Vector2(-float(i) * segment_length, float(i) * 1.5)
		_points.append(pt)
		_prev_points.append(pt)
