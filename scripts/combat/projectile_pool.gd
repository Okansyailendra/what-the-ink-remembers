class_name ProjectilePool
extends Node2D
## Object pool untuk proyektil serangan agar bebas alokasi berulang saat pertarungan.

@export var projectile_scene: PackedScene
@export var initial_pool_size: int = 16

var _available: Array[Projectile] = []


## Menyiapkan pool awal dan mendengarkan permintaan proyektil dari EventBus.
func _ready() -> void:
	EventBus.projectile_requested.connect(_on_projectile_requested)
	if projectile_scene == null:
		return
	for _i: int in range(initial_pool_size):
		_create_pooled_projectile()


## Membuat satu node Projectile baru ke dalam antrean pool.
func _create_pooled_projectile() -> Projectile:
	var instance: Projectile = projectile_scene.instantiate() as Projectile
	add_child(instance)
	instance.returned_to_pool.connect(_on_projectile_returned)
	_available.append(instance)
	return instance


## Mengambil proyektil siap pakai lalu meluncurkannya sesuai parameter.
func _on_projectile_requested(
		spawn_pos: Vector2,
		direction: Vector2,
		speed: float,
		damage_info: DamageInfo,
		color: Color
) -> void:
	var instance: Projectile = null
	if _available.is_empty():
		if projectile_scene == null:
			return
		instance = _create_pooled_projectile()
		_available.pop_back()
	else:
		instance = _available.pop_back()
	instance.launch(spawn_pos, direction, speed, damage_info, color)


## Mengembalikan proyektil ke daftar tersedia setelah selesai dipakai.
func _on_projectile_returned(instance: Projectile) -> void:
	if not (instance in _available):
		_available.append(instance)
