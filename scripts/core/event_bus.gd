extends Node
## Bus signal global untuk komunikasi terpisah antar sistem game.

# Progresi tubuh dan perubahan mode kekuatan
signal body_part_restored(part_id: StringName)
signal mode_switched(is_yokai_mode: bool)

# Status pemain (Ruas Tinta, Tenaga, Kegare, Hyotan, State)
signal player_health_changed(current_hp: int, max_hp: int)
signal player_resources_changed(tenaga: float, kegare: float)
signal player_hyotan_changed(charges: int, max_charges: int)
signal player_state_changed(state_name: String)
signal player_died

# Umpan balik tempur (hit-stop, getar kamera, angka damage debug, proyektil pool)
signal hit_stop_requested(duration_sec: float)
signal camera_shake_requested(intensity: float, duration_sec: float)
signal damage_number_requested(world_pos: Vector2, amount: int, color: Color)
signal projectile_requested(spawn_pos: Vector2, direction: Vector2, speed: float, damage_info: DamageInfo, color: Color)

# Pertarungan bos, fase, dan urutan hadiah kemenangan
signal boss_encounter_started(boss_id: StringName)
signal boss_encounter_finished(boss_id: StringName)
signal boss_health_changed(boss_id: StringName, current_hp: int, max_hp: int)
signal boss_phase_changed(boss_id: StringName, phase_number: int)
signal boss_fled(boss_id: StringName)
signal boss_reward_granted(boss_id: StringName, part_id: StringName, weapon_id: StringName, memory_id: StringName, letter_id: StringName)
signal weapon_unlocked(weapon_id: StringName)
signal memory_unlocked(memory_id: StringName)
signal letter_collected(letter_id: StringName)

# Progres cerita dan perpindahan scene
signal story_flag_changed(flag_name: StringName, value: Variant)
signal scene_change_requested(scene_path: String, spawn_point: StringName)
