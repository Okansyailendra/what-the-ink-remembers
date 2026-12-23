class_name DamageNumberPool
extends Node2D
## Object pool untuk angka damage debug agar tidak melakukan instantiate tiap serangan.

@export var number_scene: PackedScene
@export var initial_pool_size: int = 12

var _available: Array[DamageNumber] = []


## Mengisi pool di awal scene agar siap dipakai tanpa alokasi berulang.
func _ready() -> void:
	EventBus.damage_number_requested.connect(_on_damage_number_requested)
	if number_scene == null:
		return
	for _i: int in range(initial_pool_size):
		_create_pooled_instance()


## Membuat satu instance DamageNumber baru dan menyimpannya ke daftar siap pakai.
func _create_pooled_instance() -> DamageNumber:
	var instance: DamageNumber = number_scene.instantiate() as DamageNumber
	add_child(instance)
	instance.returned_to_pool.connect(_on_instance_returned)
	_available.append(instance)
	return instance


## Mengambil instance dari pool saat ada permintaan tampilan angka damage.
func _on_damage_number_requested(world_pos: Vector2, amount: int, color: Color) -> void:
	var instance: DamageNumber = null
	if _available.is_empty():
		if number_scene == null:
			return
		instance = _create_pooled_instance()
		_available.pop_back()
	else:
		instance = _available.pop_back()
	instance.play_at(world_pos, amount, color)


## Mengembalikan instance ke antrean pool setelah animasinya selesai.
func _on_instance_returned(instance: DamageNumber) -> void:
	if not (instance in _available):
		_available.append(instance)
