extends Node
## Menyimpan status progres global pemain, flag cerita, dan penghitung tersembunyi.

var story_flags: Dictionary = {}
var restored_body_parts: Array[StringName] = []
var restored_part_count: int = 0
var unlocked_abilities: Array[StringName] = []
var unlocked_weapons: Array[StringName] = []
var unlocked_memories: Array[StringName] = []
var defeated_bosses: Array[StringName] = []

# Penghitung tersembunyi penentu reaksi NPC dan ending
var empathy: int = 0
var resolve: int = 0
var collected_letters: Array[StringName] = []
var letter_count: int = 0

var current_shrine_id: StringName = &""
var is_yokai_mode: bool = false
var bonus_hyotan_charges: int = 0


## Mengubah nilai flag cerita dan memancarkan signal melalui EventBus.
func set_story_flag(flag_name: StringName, value: Variant) -> void:
	story_flags[flag_name] = value
	EventBus.story_flag_changed.emit(flag_name, value)


## Membaca nilai flag cerita dengan nilai bawaan jika belum tercatat.
func get_story_flag(flag_name: StringName, default_value: Variant = false) -> Variant:
	return story_flags.get(flag_name, default_value)


## Memeriksa apakah syarat masuk arena bos dari BossData terpenuhi.
func meets_boss_requirements(boss_data: BossData) -> bool:
	if boss_data == null:
		return false
	if restored_part_count < boss_data.required_restored_parts:
		return false
	for ability_flag: StringName in boss_data.required_ability_flags:
		if not (ability_flag in unlocked_abilities) and not bool(get_story_flag(ability_flag, false)):
			return false
	return true


## Mengecek apakah bos sudah pernah dikalahkan sebelumnya.
func is_boss_defeated(boss_id: StringName) -> bool:
	return boss_id in defeated_bosses


## Menjalankan urutan hadiah kemenangan bos lewat data BossData dan menghitung ulang flag cerita.
func apply_boss_victory_rewards(boss_data: BossData) -> void:
	if boss_data == null:
		return
	if not (boss_data.id in defeated_bosses):
		defeated_bosses.append(boss_data.id)

	# (a) Pulihkan satu bagian tubuh
	if boss_data.body_part_id != &"" and not (boss_data.body_part_id in restored_body_parts):
		restored_body_parts.append(boss_data.body_part_id)
		restored_part_count = restored_body_parts.size()
		EventBus.body_part_restored.emit(boss_data.body_part_id)

	# (b) Drop senjata unik bertanda tempa
	if boss_data.weapon_id != &"" and not (boss_data.weapon_id in unlocked_weapons):
		unlocked_weapons.append(boss_data.weapon_id)
		EventBus.weapon_unlocked.emit(boss_data.weapon_id)

	# (c) Satu kepingan ingatan Kagetora
	if boss_data.memory_id != &"" and not (boss_data.memory_id in unlocked_memories):
		unlocked_memories.append(boss_data.memory_id)
		EventBus.memory_unlocked.emit(boss_data.memory_id)

	# (d) Satu surat Sayo
	if boss_data.letter_id != &"" and not (boss_data.letter_id in collected_letters):
		collected_letters.append(boss_data.letter_id)
		letter_count = collected_letters.size()
		EventBus.letter_collected.emit(boss_data.letter_id)

	# (e) Hitung ulang flag cerita
	recalculate_story_flags()
	EventBus.boss_reward_granted.emit(
		boss_data.id,
		boss_data.body_part_id,
		boss_data.weapon_id,
		boss_data.memory_id,
		boss_data.letter_id
	)


## Menghitung ulang flag jadwal pengungkapan cerita berdasarkan jumlah bagian tubuh pulih.
func recalculate_story_flags() -> void:
	set_story_flag(&"guardians_ritual_revealed", restored_part_count >= 4)
	set_story_flag(&"seal_weakening_started", restored_part_count >= 5)
	set_story_flag(&"mentor_past_hinted", restored_part_count >= 6)
	set_story_flag(&"mentor_redemption_ready", restored_part_count >= 7)
	set_story_flag(&"false_prophecy_revealed", restored_part_count >= 9)
	set_story_flag(&"seal_gate_unlocked", restored_part_count >= 7)


## Mengatur ulang seluruh progres ke kondisi awal permainan baru.
func reset_state() -> void:
	story_flags.clear()
	restored_body_parts.clear()
	restored_part_count = 0
	unlocked_abilities.clear()
	unlocked_weapons.clear()
	unlocked_memories.clear()
	defeated_bosses.clear()
	empathy = 0
	resolve = 0
	collected_letters.clear()
	letter_count = 0
	current_shrine_id = &""
	is_yokai_mode = false
	bonus_hyotan_charges = 0
