class_name HurtboxComponent
extends Area2D
## Area penerima serangan yang meneruskan DamageInfo, menangani i-frame, dan hook parry.

signal damage_received(damage_info: DamageInfo)
signal parried(damage_info: DamageInfo)

@export var is_pogo_surface: bool = true
@export var grants_tenaga_on_hit: bool = true

var is_invincible: bool = false
var is_parry_active: bool = false


## Mengaktifkan status area penerima serangan saat masuk scene.
func _ready() -> void:
	monitorable = true


## Menerima serangan dari HitboxComponent; mengembalikan true jika berhasil di-parry.
func receive_hit(damage_info: DamageInfo) -> bool:
	if damage_info == null:
		return false
	if is_parry_active and damage_info.can_parry and not damage_info.unblockable:
		parried.emit(damage_info)
		return true
	if is_invincible:
		return false
	damage_received.emit(damage_info)
	return false
