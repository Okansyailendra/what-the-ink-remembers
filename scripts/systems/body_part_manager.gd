extends Node
## Mengelola seluruh BodyPartData (.tres), perpindahan mode Yokai/Pahlawan, pin kuil, dan flag gerak.

signal body_parts_loaded(count: int)
signal part_restored(part_id: StringName, part_data: BodyPartData)
signal mode_switched(is_yokai_mode: bool)
signal part_pin_changed(part_id: StringName, pinned_mode: StringName)
signal ability_used(part_id: StringName, ability: AbilityData)

const BODY_PARTS_DIR: String = "res://data/body_parts"

@export var mode_switch_cooldown: float = 3.0

var parts_by_id: Dictionary = {}
var ordered_parts: Array[BodyPartData] = []
var is_yokai_mode: bool = false
var restored_count: int = 0
var mode_switch_timer: float = 0.0

var _ability_cooldowns: Dictionary = {}
var _syncing_from_event_bus: bool = false


## Memuat seluruh file BodyPartData dari folder data dan menyambungkan sinyal EventBus.
func _ready() -> void:
	EventBus.body_part_restored.connect(_on_event_bus_body_part_restored)
	reload_parts()


## Mengurangi cooldown perpindahan mode global dan cooldown jurus aktif.
func _physics_process(delta: float) -> void:
	if mode_switch_timer > 0.0:
		mode_switch_timer = maxf(0.0, mode_switch_timer - delta)
	if not _ability_cooldowns.is_empty():
		var keys_to_erase: Array[StringName] = []
		for key: Variant in _ability_cooldowns.keys():
			var rem: float = float(_ability_cooldowns[key]) - delta
			if rem <= 0.0:
				keys_to_erase.append(key as StringName)
			else:
				_ability_cooldowns[key] = rem
		for k: StringName in keys_to_erase:
			_ability_cooldowns.erase(k)


## Memindai dan memuat ulang seluruh BodyPartData (.tres) dari res://data/body_parts/.
func reload_parts() -> void:
	parts_by_id.clear()
	ordered_parts.clear()
	restored_count = 0

	var dir: DirAccess = DirAccess.open(BODY_PARTS_DIR)
	if dir != null:
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while not file_name.is_empty():
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var full_path: String = "%s/%s" % [BODY_PARTS_DIR, file_name]
				var loaded: Resource = ResourceLoader.load(full_path)
				if loaded is BodyPartData:
					var dup: BodyPartData = (loaded as BodyPartData).duplicate(false) as BodyPartData
					if dup.id != &"":
						if dup.id in GameState.restored_body_parts:
							dup.restored = true
						parts_by_id[dup.id] = dup
						ordered_parts.append(dup)
						if dup.restored:
							restored_count += 1
			file_name = dir.get_next()
		dir.list_dir_end()

	ordered_parts.sort_custom(func(a: BodyPartData, b: BodyPartData) -> bool:
		return a.order_index < b.order_index
	)
	body_parts_loaded.emit(ordered_parts.size())


## Memulihkan satu bagian tubuh berdasarkan id dan menyinkronkan ke GameState serta EventBus.
func restore_part(part_id: StringName) -> bool:
	if not parts_by_id.has(part_id):
		return false
	var part: BodyPartData = parts_by_id[part_id] as BodyPartData
	if not part.restored:
		part.restored = true
		restored_count += 1
	if not (part_id in GameState.restored_body_parts):
		GameState.restored_body_parts.append(part_id)
		GameState.restored_part_count = GameState.restored_body_parts.size()
		GameState.recalculate_story_flags()

	_sync_movement_flags_to_game_state()
	part_restored.emit(part_id, part)
	if not _syncing_from_event_bus:
		EventBus.body_part_restored.emit(part_id)
	return true


## Mengganti mode global antara Yokai dan Pahlawan (dengan cooldown default 3 detik).
func try_switch_mode(ignore_cooldown: bool = false) -> bool:
	if not ignore_cooldown and mode_switch_timer > 0.0:
		return false
	is_yokai_mode = not is_yokai_mode
	mode_switch_timer = 0.0 if ignore_cooldown else mode_switch_cooldown
	GameState.is_yokai_mode = is_yokai_mode
	_sync_movement_flags_to_game_state()
	mode_switched.emit(is_yokai_mode)
	EventBus.mode_switched.emit(is_yokai_mode)
	return true


## Mengunci mode satu bagian tubuh di Kuil ("" = ikut global, "yokai", atau "hero").
func set_pinned_mode(part_id: StringName, mode: StringName) -> void:
	if not parts_by_id.has(part_id):
		return
	var clean_mode: StringName = mode
	if clean_mode != &"yokai" and clean_mode != &"hero":
		clean_mode = &""
	var part: BodyPartData = parts_by_id[part_id] as BodyPartData
	part.pinned_mode = clean_mode
	_sync_movement_flags_to_game_state()
	part_pin_changed.emit(part_id, clean_mode)


## Mengembalikan mode efektif bagian tubuh (memperhatikan pin Kuil).
func get_effective_mode(part_id: StringName) -> StringName:
	if parts_by_id.has(part_id):
		var part: BodyPartData = parts_by_id[part_id] as BodyPartData
		if part.pinned_mode == &"yokai" or part.pinned_mode == &"hero":
			return part.pinned_mode
	return &"yokai" if is_yokai_mode else &"hero"


## Mengembalikan AbilityData yang sedang aktif untuk satu bagian tubuh.
func get_active_ability(part_id: StringName) -> AbilityData:
	if not parts_by_id.has(part_id):
		return null
	var part: BodyPartData = parts_by_id[part_id] as BodyPartData
	if not part.restored:
		return null
	var eff_mode: StringName = get_effective_mode(part_id)
	return part.yokai_ability if eff_mode == &"yokai" else part.hero_ability


## Mengecek apakah satu flag gerak (mis. can_wall_cling, can_glide) sedang dibuka oleh bagian aktif.
func has_movement_flag(flag_name: StringName) -> bool:
	for part: BodyPartData in ordered_parts:
		if not part.restored:
			continue
		var ability: AbilityData = get_active_ability(part.id)
		if ability != null and flag_name in ability.grants_movement:
			return true
	return false


## Mengembalikan sisa cooldown satu jurus dalam detik.
func get_ability_cooldown_remaining(ability_id: StringName) -> float:
	return float(_ability_cooldowns.get(ability_id, 0.0))


## Mencatat bahwa suatu jurus baru saja dipakai beserta cooldown-nya.
func mark_ability_used(part_id: StringName, ability: AbilityData) -> void:
	if ability == null:
		return
	if ability.cooldown > 0.0:
		_ability_cooldowns[ability.id] = ability.cooldown
	ability_used.emit(part_id, ability)


## Mengembalikan seluruh bagian tubuh ke status belum pulih (untuk uji/reset run).
func reset_all_parts() -> void:
	for part: BodyPartData in ordered_parts:
		part.restored = false
		part.pinned_mode = &""
	restored_count = 0
	is_yokai_mode = false
	mode_switch_timer = 0.0
	_ability_cooldowns.clear()
	GameState.is_yokai_mode = false
	_sync_movement_flags_to_game_state()


## Mengambil daftar BodyPartData terurut berdasarkan order_index.
func get_all_parts() -> Array[BodyPartData]:
	return ordered_parts


## Menyinkronkan pemulihan bagian tubuh ketika EventBus.body_part_restored dipancarkan sistem lain (mis. bos kalah).
func _on_event_bus_body_part_restored(part_id: StringName) -> void:
	if _syncing_from_event_bus or not parts_by_id.has(part_id):
		return
	var part: BodyPartData = parts_by_id[part_id] as BodyPartData
	if not part.restored:
		_syncing_from_event_bus = true
		restore_part(part_id)
		_syncing_from_event_bus = false


## Menjaga daftar flag kemampuan di GameState tetap sinkron dengan bagian tubuh aktif.
func _sync_movement_flags_to_game_state() -> void:
	const FLAGS: Array[StringName] = [
		&"can_wall_cling",
		&"can_glide",
		&"can_fly",
		&"can_double_dash",
		&"can_break_walls",
	]
	for flag_name: StringName in FLAGS:
		var enabled: bool = has_movement_flag(flag_name)
		if enabled and not (flag_name in GameState.unlocked_abilities):
			GameState.unlocked_abilities.append(flag_name)
		elif not enabled and flag_name in GameState.unlocked_abilities:
			GameState.unlocked_abilities.erase(flag_name)
