class_name HitboxComponent
extends Area2D
## Area penyerang yang mengirimkan DamageInfo ke HurtboxComponent yang tersentuh.

signal hit_landed(hurtbox: HurtboxComponent, damage_info: DamageInfo)
signal hit_parried(hurtbox: HurtboxComponent, damage_info: DamageInfo)

@export var reset_target_on_exit: bool = false
@export var blocked_by_world: bool = true

var current_damage_info: DamageInfo = null
var _hit_targets: Array[HurtboxComponent] = []
var _is_active: bool = false


## Menonaktifkan monitoring di awal agar hitbox hanya aktif saat menyerang.
func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	deactivate()


## Mengaktifkan hitbox untuk satu jendela serangan dengan DamageInfo tertentu.
func activate(damage_info: DamageInfo) -> void:
	current_damage_info = damage_info
	_hit_targets.clear()
	_is_active = true
	set_deferred("monitoring", true)


## Mematikan hitbox dan membersihkan daftar target yang sudah terkena.
func deactivate() -> void:
	_is_active = false
	set_deferred("monitoring", false)
	current_damage_info = null
	_hit_targets.clear()


## Menangani masuknya Area2D lain ke dalam jangkauan hitbox.
func _on_area_entered(area: Area2D) -> void:
	if not _is_active:
		return
	_try_hit_area(area)


## Menghapus target dari daftar saat keluar jangkauan (berguna untuk hazard duri).
func _on_area_exited(area: Area2D) -> void:
	if not reset_target_on_exit:
		return
	if area is HurtboxComponent:
		_hit_targets.erase(area as HurtboxComponent)


## Memproses tabrakan dengan HurtboxComponent jika belum pernah terkena di ayunan ini.
func _try_hit_area(area: Area2D) -> void:
	if current_damage_info == null:
		return
	if not (area is HurtboxComponent):
		return
	var hurtbox: HurtboxComponent = area as HurtboxComponent
	if hurtbox in _hit_targets:
		return
	if hurtbox.owner == current_damage_info.source:
		return
	if _is_blocked_by_world(hurtbox):
		return
	_hit_targets.append(hurtbox)
	var was_parried: bool = hurtbox.receive_hit(current_damage_info)
	if was_parried:
		hit_parried.emit(hurtbox, current_damage_info)
	else:
		hit_landed.emit(hurtbox, current_damage_info)


## Mengecek apakah ada penghalang solid layer world (seperti pilar atau dinding) di antara penyerang dan target.
func _is_blocked_by_world(hurtbox: HurtboxComponent) -> bool:
	if not blocked_by_world or current_damage_info == null:
		return false
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	if space_state == null:
		return false

	var origin_node: Node2D = current_damage_info.source as Node2D
	var from_pos: Vector2 = origin_node.global_position if origin_node != null else global_position
	var target_pos: Vector2 = hurtbox.global_position
	if absf(target_pos.x - from_pos.x) > 8.0 and absf(target_pos.y - from_pos.y) <= 96.0:
		target_pos.y = clampf(from_pos.y, hurtbox.global_position.y - 48.0, hurtbox.global_position.y + 48.0)

	if from_pos.is_equal_approx(target_pos):
		return false

	var exclude: Array[RID] = []
	for _attempt: int in range(4):
		var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from_pos, target_pos, 1, exclude)
		query.collide_with_bodies = true
		query.collide_with_areas = false
		var hit: Dictionary = space_state.intersect_ray(query)
		if hit.is_empty():
			return false
		var collider: Object = hit.get("collider")
		if _is_one_way_body(collider):
			var rid_val: RID = hit.get("rid", RID())
			if rid_val.is_valid():
				exclude.append(rid_val)
				continue
			return false
		return true
	return false


## Mengabaikan platform satu arah agar serangan dari atas/bawah platform tidak ikut terblokir.
func _is_one_way_body(collider: Object) -> bool:
	if not (collider is CollisionObject2D):
		return false
	var col_obj: CollisionObject2D = collider as CollisionObject2D
	for child: Node in col_obj.get_children():
		if child is CollisionShape2D and (child as CollisionShape2D).one_way_collision:
			return true
	return false
