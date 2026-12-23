class_name DamageNumber
extends Label
## Label angka damage yang dipinjam dari object pool lalu dikembalikan otomatis.

signal returned_to_pool(instance: DamageNumber)

@export var float_speed: float = 55.0
@export var lifetime: float = 0.65

var _elapsed: float = 0.0
var _is_playing: bool = false


## Menyiapkan node dalam keadaan nonaktif saat awal masuk pool.
func _ready() -> void:
	set_process(false)
	visible = false


## Menampilkan angka damage di posisi dunia tertentu dengan warna sesuai tipe.
func play_at(world_position: Vector2, damage_amount: int, display_color: Color = Color.WHITE) -> void:
	global_position = world_position + Vector2(-18.0, -24.0)
	text = str(damage_amount)
	modulate = display_color
	_elapsed = 0.0
	_is_playing = true
	visible = true
	set_process(true)


## Menggerakkan angka ke atas dan memudarkan opasitas sebelum kembali ke pool.
func _process(delta: float) -> void:
	if not _is_playing:
		return
	_elapsed += delta
	global_position.y -= float_speed * delta
	var progress: float = clampf(_elapsed / lifetime, 0.0, 1.0)
	modulate.a = 1.0 - progress
	if _elapsed >= lifetime:
		_is_playing = false
		visible = false
		set_process(false)
		returned_to_pool.emit(self)
