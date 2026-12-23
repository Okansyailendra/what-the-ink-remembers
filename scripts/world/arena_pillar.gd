class_name ArenaPillar
extends StaticBody2D
## Pilar rintangan arena untuk memicu mekanik momen terbuka saat ditabrak bos.

@export var hits_to_break: int = 2

@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var body_rect: ColorRect = get_node_or_null("Visual") as ColorRect
@onready var body_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var status_label: Label = $Label

var _base_color: Color = Color(0.45, 0.36, 0.28, 1.0)
var _cracked_color: Color = Color(0.62, 0.42, 0.24, 1.0)
var _hit_flash_timer: float = 0.0
var _crash_count: int = 0
var _is_open: bool = false


## Mengatur warna dasar pilar saat masuk arena.
func _ready() -> void:
	reset_pillar()


## Memperbarui efek kilat singkat setelah pilar ditabrak bos.
func _process(delta: float) -> void:
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
		if _hit_flash_timer <= 0.0 and not _is_open:
			if body_rect != null:
				body_rect.color = _cracked_color if _crash_count > 0 else _base_color
			if body_sprite != null:
				body_sprite.modulate = Color(1.0, 0.72, 0.55, 1.0) if _crash_count > 0 else Color.WHITE


## Dipanggil ketika bos menabrak pilar untuk memberi umpan balik visual dan membuka jalan bila hancur.
func on_boss_crashed() -> void:
	if _is_open:
		return
	_crash_count += 1
	_hit_flash_timer = 0.45
	if body_rect != null:
		body_rect.color = Color(0.95, 0.65, 0.25, 1.0)
	if body_sprite != null:
		body_sprite.modulate = Color(1.2, 0.75, 0.35, 1.0)
	EventBus.camera_shake_requested.emit(10.0, 0.22)
	if hits_to_break > 0 and _crash_count >= hits_to_break:
		set_open(true, "PILAR HANCUR")
	elif status_label != null:
		status_label.text = "PILAR RETAK (%d/%d)" % [_crash_count, hits_to_break]


## Membuka atau menutup penghalang pilar (nonaktifkan collider & pudarkan visual).
func set_open(opened: bool, custom_label: String = "") -> void:
	_is_open = opened
	if body_collision != null:
		body_collision.set_deferred("disabled", opened)
	if body_rect != null:
		body_rect.visible = not opened
	if body_sprite != null:
		body_sprite.visible = not opened
	if status_label != null:
		if not custom_label.is_empty():
			status_label.text = custom_label
		else:
			status_label.text = "PILAR TERBUKA" if opened else "PILAR ARENA"


## Mengembalikan pilar ke kondisi utuh untuk pertarungan baru.
func reset_pillar() -> void:
	_crash_count = 0
	_hit_flash_timer = 0.0
	set_open(false, "PILAR ARENA")
	if body_rect != null:
		body_rect.color = _base_color
	if body_sprite != null:
		body_sprite.modulate = Color.WHITE
