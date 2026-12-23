class_name InkTrail
extends Line2D
## Pita jejak kuas tinta kaligrafi (weapon smear trail) yang mengikuti ujung senjata secara mulus.

@export var max_points: int = 16
@export var point_lifetime: float = 0.16
@export var sample_node: Node2D
@export var trail_width: float = 28.0
@export var base_color: Color = Color(0.98, 0.94, 0.86, 0.92)
@export var tail_color: Color = Color(0.18, 0.14, 0.14, 0.0)

var _emitting: bool = false
var _samples: Array[Dictionary] = []


## Menyiapkan kurva lebar meruncing, gradasi tinta, dan koordinat global.
func _ready() -> void:
	top_level = true
	clear_points()
	width = trail_width
	joint_mode = Line2D.LINE_JOINT_ROUND
	begin_cap_mode = Line2D.LINE_CAP_ROUND
	end_cap_mode = Line2D.LINE_CAP_ROUND
	antialiased = true

	var wc: Curve = Curve.new()
	wc.add_point(Vector2(0.0, 0.06))
	wc.add_point(Vector2(0.65, 0.72))
	wc.add_point(Vector2(1.0, 1.0))
	width_curve = wc
	_rebuild_gradient(base_color, tail_color)


## Memperbarui umur titik dan menambah posisi ujung senjata baru saat aktif.
func _process(delta: float) -> void:
	var kept: Array[Dictionary] = []
	for item: Dictionary in _samples:
		var age: float = float(item["age"]) + delta
		if age < point_lifetime:
			item["age"] = age
			kept.append(item)
	_samples = kept

	if _emitting and sample_node != null and is_instance_valid(sample_node):
		var pos: Vector2 = sample_node.global_position
		if _samples.is_empty() or pos.distance_squared_to(_samples[_samples.size() - 1]["pos"]) > 9.0:
			_samples.append({"pos": pos, "age": 0.0})
			while _samples.size() > max_points:
				_samples.remove_at(0)

	clear_points()
	for item: Dictionary in _samples:
		add_point(item["pos"])


## Menyalakan atau mematikan perekaman titik jejak senjata.
func set_emitting(active: bool) -> void:
	if active and not _emitting:
		_samples.clear()
		if sample_node != null and is_instance_valid(sample_node):
			_samples.append({"pos": sample_node.global_position, "age": 0.0})
	_emitting = active


## Mengubah warna sapuan tinta secara dinamis (mis. merah untuk kombo berat / emas untuk parry).
func set_tint(head_col: Color, end_col: Color = Color(0.14, 0.1, 0.1, 0.0), width_mult: float = 1.0) -> void:
	base_color = head_col
	tail_color = end_col
	width = trail_width * width_mult
	_rebuild_gradient(head_col, end_col)


## Membersihkan jejak seketika (dipakai saat teleport/respawn).
func clear_trail() -> void:
	_emitting = false
	_samples.clear()
	clear_points()


## Membangun ulang gradasi warna pita tinta dari ekor (0) ke ujung bilah (1).
func _rebuild_gradient(head_col: Color, end_col: Color) -> void:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, end_col)
	grad.add_point(0.55, Color(head_col.r, head_col.g, head_col.b, head_col.a * 0.55))
	grad.set_color(grad.get_point_count() - 1, head_col)
	gradient = grad
