class_name Projectile
extends Area2D
## Proyektil berbasis object pool untuk serangan jarak jauh (telegraf biru indigo).

signal returned_to_pool(instance: Projectile)

@export var max_lifetime: float = 3.0

const TEX_OFUDA_PROJECTILE: Texture2D = preload("res://assets/art/ui/skills/ofuda_projectile.png")

@onready var visual_rect: ColorRect = $VisualRect

var _ofuda_sprite: Sprite2D = null
var _direction: Vector2 = Vector2.RIGHT
var _speed: float = 500.0
var _damage_info: DamageInfo
var _elapsed: float = 0.0
var _is_active: bool = false


## Menyiapkan sinyal tabrakan dan menonaktifkan proyektil saat awal masuk pool.
func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	_deactivate()


## Meluncurkan proyektil dari posisi, arah, kecepatan, dan DamageInfo tertentu.
func launch(
		spawn_pos: Vector2,
		direction: Vector2,
		speed: float,
		damage_info: DamageInfo,
		color: Color
) -> void:
	global_position = spawn_pos
	_direction = direction.normalized()
	_speed = speed
	_damage_info = damage_info
	_elapsed = 0.0
	_is_active = true
	if visual_rect != null:
		visual_rect.color = color
	var is_player_ofuda: bool = damage_info != null and damage_info.source is Player and TEX_OFUDA_PROJECTILE != null
	if is_player_ofuda:
		if _ofuda_sprite == null:
			_ofuda_sprite = Sprite2D.new()
			_ofuda_sprite.name = "OfudaSprite"
			_ofuda_sprite.texture = TEX_OFUDA_PROJECTILE
			_ofuda_sprite.scale = Vector2(0.32, 0.32)
			add_child(_ofuda_sprite)
		_ofuda_sprite.visible = true
		_ofuda_sprite.rotation = _direction.angle()
		if visual_rect != null:
			visual_rect.visible = false
	else:
		if _ofuda_sprite != null:
			_ofuda_sprite.visible = false
		if visual_rect != null:
			visual_rect.visible = true
	visible = true
	monitoring = true
	set_physics_process(true)


## Menggerakkan proyektil lurus tiap frame fisika hingga mengenai target atau kedaluwarsa.
func _physics_process(delta: float) -> void:
	if not _is_active:
		return
	global_position += _direction * _speed * delta
	_elapsed += delta
	if _elapsed >= max_lifetime:
		_return_to_pool()


## Menangani sentuhan dengan HurtboxComponent pemain atau lawan.
func _on_area_entered(area: Area2D) -> void:
	if not _is_active or _damage_info == null:
		return
	if not (area is HurtboxComponent):
		return
	var hurtbox: HurtboxComponent = area as HurtboxComponent
	if hurtbox.owner == _damage_info.source:
		return
	if _damage_info.source is Player:
		VfxSpawner.spawn_ofuda_impact(self, global_position)
	hurtbox.receive_hit(_damage_info)
	_return_to_pool()


## Menghilangkan proyektil saat menabrak dinding atau lantai (layer world).
func _on_body_entered(_body: Node2D) -> void:
	if _is_active:
		_return_to_pool()


## Mematikan proyektil dan mengembalikannya ke ProjectilePool.
func _return_to_pool() -> void:
	_deactivate()
	returned_to_pool.emit(self)


## Mengatur status nonaktif tanpa menghapus node dari scene tree.
func _deactivate() -> void:
	_is_active = false
	_damage_info = null
	visible = false
	set_deferred("monitoring", false)
	set_physics_process(false)
