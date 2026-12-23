class_name PlayerCombat
extends Node
## Mengelola kombo 3 pukulan Samurai (WINDUP -> ACTIVE -> RECOVER), heavy charge, serangan udara, pogo, dan parry.

enum AttackPhase {
	NONE,
	WINDUP,
	ACTIVE,
	RECOVER,
}

signal attack_started(attack_label: String)
signal attack_phase_changed(phase: AttackPhase, attack_label: String)
signal attack_finished
signal parry_succeeded(damage_info: DamageInfo)

const TEX_INK_SLASH: Texture2D = preload("res://assets/art/fx/ink_slash.png")

var owner_body: CharacterBody2D
var config: PlayerConfig
var movement: PlayerMovement
var resources: PlayerResources

var front_hitbox: HitboxComponent
var down_hitbox: HitboxComponent
var heavy_hitbox: HitboxComponent
var hurtbox: HurtboxComponent

var slash_visual: ColorRect
var pogo_visual: ColorRect
var parry_visual: ColorRect

var is_attacking: bool = false
var is_charging_heavy: bool = false
var is_parrying: bool = false
var attack_phase: AttackPhase = AttackPhase.NONE

var _combo_step: int = 0
var _combo_reset_timer: float = 0.0
var _combo_buffered: bool = false
var _phase_timer: float = 0.0
var _phase_duration: float = 0.0
var _charge_timer: float = 0.0
var _parry_timer: float = 0.0
var _parry_cooldown_timer: float = 0.0
var _parry_clash_timer: float = 0.0
var _parry_clash_duration: float = 0.26
var _parry_clash_heavy: bool = false
var _active_attack_label: String = ""

var _pending_hitbox: HitboxComponent = null
var _pending_damage: DamageInfo = null
var _pending_lunge: float = 0.0
var _pending_slash_offset: Vector2 = Vector2(58.0, -4.0)
var _pending_slash_scale: Vector2 = Vector2(0.2, 0.22)
var _pending_slash_start_rot: float = -0.55
var _pending_slash_end_rot: float = 0.45
var _pending_slash_color: Color = Color(1.0, 0.96, 0.9)
var _pending_active_dur: float = 0.11
var _pending_recover_dur: float = 0.15
var _heavy_ghost_timer: float = 0.0
var _heavy_iframe_active: bool = false


## Menyambungkan seluruh referensi hitbox, hurtbox, visual ayunan, dan sinyal hit.
func setup(
		p_owner: CharacterBody2D,
		p_config: PlayerConfig,
		p_movement: PlayerMovement,
		p_resources: PlayerResources,
		p_front_hitbox: HitboxComponent,
		p_down_hitbox: HitboxComponent,
		p_heavy_hitbox: HitboxComponent,
		p_hurtbox: HurtboxComponent,
		p_slash_visual: ColorRect,
		p_pogo_visual: ColorRect,
		p_parry_visual: ColorRect
) -> void:
	owner_body = p_owner
	config = p_config
	movement = p_movement
	resources = p_resources
	front_hitbox = p_front_hitbox
	down_hitbox = p_down_hitbox
	heavy_hitbox = p_heavy_hitbox
	hurtbox = p_hurtbox
	slash_visual = p_slash_visual
	pogo_visual = p_pogo_visual
	parry_visual = p_parry_visual

	for hitbox: HitboxComponent in [front_hitbox, down_hitbox, heavy_hitbox]:
		if hitbox != null and not hitbox.hit_landed.is_connected(_on_hit_landed):
			hitbox.hit_landed.connect(_on_hit_landed)
	if hurtbox != null and not hurtbox.parried.is_connected(_on_hurtbox_parried):
		hurtbox.parried.connect(_on_hurtbox_parried)

	_hide_attack_visuals()


## Memproses input tempur, buffer kombo, dan siklus WINDUP -> ACTIVE -> RECOVER.
func process_combat(delta: float, input_locked: bool) -> void:
	if config == null or owner_body == null:
		return

	_update_timers(delta)

	if input_locked:
		return

	# Hook Parry
	if config.parry_enabled and Input.is_action_just_pressed("parry"):
		_try_start_parry()

	if is_parrying:
		return

	# Menahan dan melepas Heavy Attack Charge (Iaijutsu)
	if Input.is_action_just_pressed("heavy_attack") and not is_attacking and not is_charging_heavy:
		is_charging_heavy = true
		_charge_timer = 0.0
		_active_attack_label = "CHARGING_HEAVY"
		return

	if is_charging_heavy:
		_charge_timer += delta
		var max_hold: float = config.heavy_charge_time + maxf(0.0, config.heavy_auto_release_delay)
		if _charge_timer >= max_hold:
			_execute_heavy_attack()
		elif not Input.is_action_pressed("heavy_attack"):
			if _charge_timer >= config.heavy_charge_time:
				_execute_heavy_attack()
			else:
				is_charging_heavy = false
				_charge_timer = 0.0
				_active_attack_label = ""
		return

	# Serangan ringan darat (kombo 3), udara, dan pogo bawah dengan input buffer
	if Input.is_action_just_pressed("attack"):
		if is_attacking:
			if attack_phase == AttackPhase.ACTIVE or attack_phase == AttackPhase.RECOVER:
				_combo_buffered = true
			return
		if not owner_body.is_on_floor():
			if Input.is_action_pressed("move_down"):
				_execute_pogo_attack()
			else:
				_execute_air_attack()
		else:
			_execute_light_combo()


## Membatalkan serangan atau charge aktif (dipakai untuk dash-cancel dan saat terluka).
func cancel_combat() -> void:
	is_attacking = false
	is_charging_heavy = false
	_combo_buffered = false
	_phase_timer = 0.0
	_phase_duration = 0.0
	_charge_timer = 0.0
	_active_attack_label = ""
	_pending_hitbox = null
	_pending_damage = null
	attack_phase = AttackPhase.NONE
	_clear_heavy_dash_iframe()
	_deactivate_all_hitboxes()
	_hide_attack_visuals()
	attack_phase_changed.emit(AttackPhase.NONE, "")
	attack_finished.emit()


## Mengecek apakah pemain sedang meluncur dalam fase aktif tebasan Iaijutsu (Heavy Dash).
func is_heavy_dashing() -> bool:
	return is_attacking and attack_phase == AttackPhase.ACTIVE and _active_attack_label == "HEAVY_ATTACK"


## Mengakhiri kebal sementara dari Iaijutsu dash bila bukan dari dash reguler.
func _clear_heavy_dash_iframe() -> void:
	if not _heavy_iframe_active:
		return
	_heavy_iframe_active = false
	if movement != null and movement.health != null and not movement.is_dashing:
		movement.health.set_dash_invincible(false)


## Mengembalikan progres fase serangan aktif dari 0.0 (awal fase) hingga 1.0 (akhir fase).
func get_phase_progress() -> float:
	if _phase_duration <= 0.0001:
		return 1.0
	return clampf(1.0 - (_phase_timer / _phase_duration), 0.0, 1.0)


## Mengembalikan rasio progres charge serangan berat (0.0 sampai 1.0) untuk umpan balik visual.
func get_heavy_charge_ratio() -> float:
	if not is_charging_heavy or config == null or config.heavy_charge_time <= 0.0:
		return 0.0
	return clampf(_charge_timer / config.heavy_charge_time, 0.0, 1.0)


## Mengembalikan label aksi tempur aktif untuk HUD debug dan pemilih pose.
func get_combat_label() -> String:
	if is_parrying:
		return "PARRY"
	if is_charging_heavy:
		return "HEAVY_READY" if get_heavy_charge_ratio() >= 1.0 else "CHARGE_HEAVY"
	if is_attacking:
		return _active_attack_label
	return ""


## Memperbarui transisi fase WINDUP -> ACTIVE -> RECOVER dan eksekusi buffer kombo.
func _update_timers(delta: float) -> void:
	if _combo_reset_timer > 0.0 and not is_attacking:
		_combo_reset_timer = maxf(0.0, _combo_reset_timer - delta)
		if _combo_reset_timer <= 0.0:
			_combo_step = 0

	if is_attacking:
		if is_heavy_dashing() and owner_body != null and config != null:
			var dash_dir: int = movement.facing_dir if movement != null else 1
			owner_body.velocity = Vector2(float(dash_dir) * config.heavy_dash_speed, 0.0)
			_heavy_ghost_timer -= delta
			if _heavy_ghost_timer <= 0.0:
				_heavy_ghost_timer = 0.032
				var anim: AnimatedSprite2D = owner_body.get_node_or_null("VisualRoot/PlayerAnim") as AnimatedSprite2D
				if anim != null and anim.sprite_frames != null:
					var cur_tex: Texture2D = anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
					if cur_tex != null:
						var sc: Vector2 = Vector2(anim.scale.x * float(dash_dir), anim.scale.y)
						VfxSpawner.spawn_afterimage(owner_body, anim.global_position, sc, cur_tex, Color(0.95, 0.72, 0.3, 0.42))
		_phase_timer -= delta
		if _phase_timer <= 0.0:
			match attack_phase:
				AttackPhase.WINDUP:
					_enter_active_phase()
				AttackPhase.ACTIVE:
					_enter_recover_phase()
				AttackPhase.RECOVER:
					_finish_attack_cycle()

	if _parry_cooldown_timer > 0.0:
		_parry_cooldown_timer = maxf(0.0, _parry_cooldown_timer - delta)

	if _parry_clash_timer > 0.0:
		_parry_clash_timer = maxf(0.0, _parry_clash_timer - delta)

	if is_parrying:
		_parry_timer -= delta
		if _parry_timer <= 0.0:
			is_parrying = false
			if hurtbox != null:
				hurtbox.is_parry_active = false
			if parry_visual != null:
				parry_visual.visible = false


## Menjalankan tahap ancang-ancang (WINDUP) sebelum hitbox dan slash aktif.
func _begin_three_phase_attack(
		label: String,
		windup_dur: float,
		active_dur: float,
		recover_dur: float,
		hitbox: HitboxComponent,
		damage_info: DamageInfo,
		lunge_speed: float,
		slash_offset: Vector2,
		slash_scale: Vector2,
		slash_start_rot: float,
		slash_end_rot: float,
		slash_color: Color
) -> void:
	is_attacking = true
	_combo_buffered = false
	_active_attack_label = label
	_pending_hitbox = hitbox
	_pending_damage = damage_info
	_pending_lunge = lunge_speed
	_pending_active_dur = maxf(0.05, active_dur)
	_pending_recover_dur = maxf(0.06, recover_dur)
	_pending_slash_offset = slash_offset
	_pending_slash_scale = slash_scale
	_pending_slash_start_rot = slash_start_rot
	_pending_slash_end_rot = slash_end_rot
	_pending_slash_color = slash_color

	attack_phase = AttackPhase.WINDUP
	_phase_duration = maxf(0.03, windup_dur)
	_phase_timer = _phase_duration
	attack_started.emit(_active_attack_label)
	attack_phase_changed.emit(AttackPhase.WINDUP, _active_attack_label)


## Memasuki fase ayunan aktif: lunge maju, aktifkan hitbox, dan lepaskan sapuan tinta mandiri.
func _enter_active_phase() -> void:
	attack_phase = AttackPhase.ACTIVE
	_phase_duration = _pending_active_dur
	_phase_timer = _phase_duration

	if _active_attack_label == "HEAVY_ATTACK" and owner_body != null and config != null:
		var h_dir: int = movement.facing_dir if movement != null else 1
		owner_body.velocity = Vector2(float(h_dir) * config.heavy_dash_speed, 0.0)
		_heavy_ghost_timer = 0.0
		if movement != null and movement.health != null:
			_heavy_iframe_active = true
			movement.health.set_dash_invincible(true)
		VfxSpawner.spawn_dust_puff(owner_body, owner_body.global_position + Vector2(-float(h_dir) * 14.0, 36.0), 8, 150.0)
	elif movement != null and _pending_lunge > 0.0:
		movement.apply_attack_impulse(_pending_lunge)
	if _pending_hitbox != null and _pending_damage != null:
		_pending_hitbox.activate(_pending_damage)

	# Efek khusus jurus Cakar Oni (3 cakaran raksasa tinta merah-bara + gelombang kejut, bukan slash biasa)
	var dir_fx: int = movement.facing_dir if movement != null else 1
	if _active_attack_label == "CAKAR_ONI":
		VfxSpawner.spawn_oni_claw_rend(owner_body, owner_body.global_position + Vector2(float(dir_fx) * 58.0, -8.0), dir_fx)
		EventBus.camera_shake_requested.emit(10.0, 0.22)
	else:
		# Lewati ink_slash.png tambahan untuk semua serangan yang memakai smear bawaan attack_1.png (sisakan hanya greybox / POGO)
		var has_baked_smear: bool = _active_attack_label != "POGO" and owner_body.get_node_or_null("VisualRoot/PlayerAnim") != null
		if not has_baked_smear:
			var world_pos: Vector2 = owner_body.global_position + Vector2(_pending_slash_offset.x * float(dir_fx), _pending_slash_offset.y)
			VfxSpawner.spawn_slash_arc(
				owner_body,
				world_pos,
				dir_fx,
				TEX_INK_SLASH,
				_pending_slash_scale,
				_pending_slash_start_rot,
				_pending_slash_end_rot,
				_pending_slash_color,
				_pending_active_dur + 0.14
			)
	attack_phase_changed.emit(AttackPhase.ACTIVE, _active_attack_label)


## Menutup hitbox dan menahan pose follow-through selama fase RECOVER.
func _enter_recover_phase() -> void:
	if _active_attack_label == "HEAVY_ATTACK" and owner_body != null:
		owner_body.velocity.x *= 0.22
	_clear_heavy_dash_iframe()
	attack_phase = AttackPhase.RECOVER
	_phase_duration = _pending_recover_dur
	_phase_timer = _phase_duration
	_deactivate_all_hitboxes()
	attack_phase_changed.emit(AttackPhase.RECOVER, _active_attack_label)

	# Jika pemain menekan attack di akhir ayunan kombo darat, izinkan potong recover sedikit di 40%
	if _combo_buffered and owner_body.is_on_floor() and _active_attack_label in ["COMBO_1", "COMBO_2"]:
		_phase_timer = minf(_phase_timer, 0.06)


## Menyelesaikan siklus serangan dan langsung lanjut ke kombo berikutnya bila di-buffer.
func _finish_attack_cycle() -> void:
	var play_next: bool = _combo_buffered
	var prev_label: String = _active_attack_label
	_combo_buffered = false
	is_attacking = false
	attack_phase = AttackPhase.NONE
	_phase_timer = 0.0
	_phase_duration = 0.0
	_active_attack_label = ""
	_pending_hitbox = null
	_pending_damage = null
	_deactivate_all_hitboxes()
	attack_phase_changed.emit(AttackPhase.NONE, "")
	attack_finished.emit()

	if play_next and prev_label in ["COMBO_1", "COMBO_2"] and owner_body.is_on_floor():
		_execute_light_combo()


## Menjalankan kombo ringan 3 pukulan Samurai (Kesagiri -> Gyakukesagiri -> Tebasan Kepala).
func _execute_light_combo() -> void:
	var step: int = _combo_step
	var damages: Array[int] = config.light_combo_damages
	var damage_amount: int = damages[step] if step < damages.size() else 10
	var dmg_mult: float = resources.get_damage_multiplier() if resources != null else 1.0
	var dir: int = movement.facing_dir if movement != null else 1
	var kb_mult: float = 1.45 if step == 2 else 1.0
	var info: DamageInfo = DamageInfo.create(
		roundi(float(damage_amount) * dmg_mult),
		DamageInfo.AttackType.NORMAL,
		owner_body,
		Vector2(float(dir) * config.attack_knockback_x * kb_mult, -75.0 if step == 2 else -45.0),
		false,
		false,
		0.35 if step == 2 else 0.0,
		config.hit_stop_duration * (1.25 if step == 2 else 1.0),
		false
	)

	var windup: float = config.light_windup_durations[step] if step < config.light_windup_durations.size() else 0.09
	var active: float = config.light_active_durations[step] if step < config.light_active_durations.size() else 0.11
	var recover: float = config.light_recover_durations[step] if step < config.light_recover_durations.size() else 0.15
	var lunge: float = config.attack_lunge_impulses[step] if step < config.attack_lunge_impulses.size() else config.combo_forward_impulse

	_combo_reset_timer = config.combo_reset_window
	_combo_step = (step + 1) % maxi(1, damages.size())

	if step == 0:
		_begin_three_phase_attack("COMBO_1", windup, active, recover, front_hitbox, info, lunge, Vector2(56.0, -6.0), Vector2(0.19, 0.21), -0.52, 0.38, Color(1.0, 0.96, 0.88))
	elif step == 1:
		_begin_three_phase_attack("COMBO_2", windup, active, recover, front_hitbox, info, lunge, Vector2(58.0, -10.0), Vector2(0.2, -0.22), 0.56, -0.44, Color(1.0, 0.84, 0.68))
	else:
		_begin_three_phase_attack("COMBO_3", windup, active, recover, heavy_hitbox, info, lunge, Vector2(66.0, -2.0), Vector2(0.27, 0.29), -0.78, 0.58, Color(1.0, 0.5, 0.32))


## Menjalankan serangan udara ke depan dengan ancang-ancang singkat.
func _execute_air_attack() -> void:
	var dmg_mult: float = resources.get_damage_multiplier() if resources != null else 1.0
	var dir: int = movement.facing_dir if movement != null else 1
	var info: DamageInfo = DamageInfo.create(
		roundi(float(config.air_attack_damage) * dmg_mult),
		DamageInfo.AttackType.NORMAL,
		owner_body,
		Vector2(float(dir) * config.attack_knockback_x, -50.0),
		false,
		false,
		0.0,
		config.hit_stop_duration,
		false
	)
	_begin_three_phase_attack("AIR_ATTACK", 0.055, 0.1, 0.12, front_hitbox, info, 0.0, Vector2(54.0, -4.0), Vector2(0.18, 0.2), -0.45, 0.35, Color(0.92, 0.96, 1.0))


## Menjalankan serangan pogo ke bawah saat berada di udara.
func _execute_pogo_attack() -> void:
	var dmg_mult: float = resources.get_damage_multiplier() if resources != null else 1.0
	var info: DamageInfo = DamageInfo.create(
		roundi(float(config.air_attack_damage) * dmg_mult),
		DamageInfo.AttackType.NORMAL,
		owner_body,
		Vector2(0.0, 120.0),
		false,
		false,
		0.0,
		config.hit_stop_duration,
		true
	)
	_begin_three_phase_attack("POGO", 0.045, 0.12, 0.1, down_hitbox, info, 0.0, Vector2(0.0, 56.0), Vector2(0.17, 0.2), 1.2, 1.95, Color(0.95, 0.98, 1.0))


## Melepaskan serangan berat Iaijutsu setelah charge selesai (25 damage + stagger).
func _execute_heavy_attack() -> void:
	is_charging_heavy = false
	_charge_timer = 0.0
	var dmg_mult: float = resources.get_damage_multiplier() if resources != null else 1.0
	var dir: int = movement.facing_dir if movement != null else 1
	var info: DamageInfo = DamageInfo.create(
		roundi(float(config.heavy_attack_damage) * dmg_mult),
		DamageInfo.AttackType.HEAVY,
		owner_body,
		Vector2(float(dir) * config.heavy_knockback_x, -120.0),
		false,
		true,
		config.heavy_stagger_duration,
		config.hit_stop_duration * 1.35,
		false
	)
	_begin_three_phase_attack(
		"HEAVY_ATTACK",
		config.heavy_windup_duration,
		config.heavy_active_duration,
		config.heavy_recover_duration,
		heavy_hitbox,
		info,
		340.0,
		Vector2(74.0, -4.0),
		Vector2(0.31, 0.3),
		-0.72,
		0.56,
		Color(1.0, 0.62, 0.24)
	)


## Menjalankan jurus aktif Tangan Kanan (Cakar Oni / Ofuda Segel).
func try_use_right_arm_ability() -> bool:
	if is_attacking or resources == null or owner_body == null:
		return false
	var ability: AbilityData = BodyPartManager.get_active_ability(&"right_arm")
	if ability == null:
		return false
	if BodyPartManager.get_ability_cooldown_remaining(ability.id) > 0.0:
		return false

	var dir: int = movement.facing_dir if movement != null else 1
	var dmg_mult: float = resources.get_damage_multiplier()
	if ability.mode == AbilityData.ModeType.YOKAI:
		resources.add_kegare(ability.cost)
		var info: DamageInfo = DamageInfo.create(
			roundi(float(ability.damage) * dmg_mult),
			DamageInfo.AttackType.HEAVY,
			owner_body,
			Vector2(float(dir) * 430.0, -145.0),
			false,
			true,
			0.9,
			config.hit_stop_duration * 1.25,
			false
		)
		_begin_three_phase_attack("CAKAR_ONI", 0.11, 0.14, 0.2, heavy_hitbox, info, 290.0, Vector2(68.0, -4.0), Vector2(0.3, 0.32), -0.68, 0.66, Color(0.96, 0.24, 0.2))
	else:
		if resources.is_hero_ability_locked():
			return false
		if not resources.spend_tenaga(ability.cost):
			return false
		var proj_info: DamageInfo = DamageInfo.create(
			roundi(float(ability.damage) * dmg_mult),
			DamageInfo.AttackType.INDIGO,
			owner_body,
			Vector2(float(dir) * 180.0, -40.0),
			false,
			false,
			0.0,
			0.04,
			false
		)
		var origin: Vector2 = owner_body.global_position + Vector2(float(dir) * 34.0, -6.0)
		VfxSpawner.spawn_ofuda_cast_seal(owner_body, origin)
		EventBus.projectile_requested.emit(origin, Vector2(float(dir), 0.0), 760.0, proj_info, Color(0.95, 0.85, 0.35, 1.0))
		_active_attack_label = "OFUDA_SEGEL"
		attack_started.emit(_active_attack_label)

	BodyPartManager.mark_ability_used(&"right_arm", ability)
	return true


## Membuka jendela parry 0,18 detik (atau 0,25 detik jika Perisai Parry aktif) bila tidak cooldown.
func _try_start_parry() -> void:
	if is_parrying or _parry_cooldown_timer > 0.0:
		return
	cancel_combat()
	is_parrying = true
	var left_ab: AbilityData = BodyPartManager.get_active_ability(&"left_arm")
	var parry_dur: float = 0.25 if (left_ab != null and &"parry_window_025" in left_ab.effect_tags) else config.parry_window
	_parry_timer = parry_dur
	_parry_cooldown_timer = config.parry_cooldown
	if hurtbox != null:
		hurtbox.is_parry_active = true
	var has_frame_anim: bool = owner_body.get_node_or_null("VisualRoot/PlayerAnim") != null
	if parry_visual != null:
		parry_visual.visible = not has_frame_anim


## Merespons serangan yang mengenai HurtboxComponent lawan atau duri pogo.
func _on_hit_landed(hurtbox_hit: HurtboxComponent, damage_info: DamageInfo) -> void:
	if damage_info.is_pogo_attack and hurtbox_hit.is_pogo_surface and movement != null:
		movement.apply_pogo_bounce()
	if hurtbox_hit.grants_tenaga_on_hit and resources != null and config != null:
		resources.add_tenaga(config.tenaga_gain_per_hit)
	VfxSpawner.spawn_hit_burst(owner_body, hurtbox_hit.global_position, Color(0.96, 0.42, 0.22, 1.0) if damage_info.attack_type == DamageInfo.AttackType.HEAVY else Color(0.95, 0.9, 0.8, 1.0), 16 if damage_info.attack_type == DamageInfo.AttackType.HEAVY else 10)
	VfxSpawner.spawn_hit_burst(owner_body, hurtbox_hit.global_position, Color(0.14, 0.11, 0.12, 0.95), 8)
	EventBus.hit_stop_requested.emit(damage_info.hit_stop_duration)
	if config != null:
		var shake_mult: float = 1.35 if damage_info.attack_type == DamageInfo.AttackType.HEAVY else 1.0
		EventBus.camera_shake_requested.emit(config.screen_shake_intensity * shake_mult, config.screen_shake_duration)


## Mengecek apakah pemain sedang dalam reaksi benturan tangkis pasca-parry berhasil.
func is_parry_clashing() -> bool:
	return _parry_clash_timer > 0.0


## Mengembalikan apakah tangkisan terakhir menahan serangan berat (untuk memilih pose parry_2).
func is_parry_clash_heavy() -> bool:
	return _parry_clash_heavy


## Mengembalikan progres animasi benturan tangkis (0.0 -> 1.0).
func get_parry_clash_progress() -> float:
	if _parry_clash_duration <= 0.001:
		return 1.0
	return clampf(1.0 - (_parry_clash_timer / _parry_clash_duration), 0.0, 1.0)


## Memberi stagger musuh, dorongan balik sesuai berat senjata, dan efek tangkis adaptif saat parry berhasil.
func _on_hurtbox_parried(damage_info: DamageInfo) -> void:
	is_parrying = false
	_parry_timer = 0.0
	if hurtbox != null:
		hurtbox.is_parry_active = false
	if parry_visual != null:
		parry_visual.visible = false

	var w_kind: StringName = damage_info.weapon_kind if damage_info != null else &"blade"
	var w_weight: float = damage_info.impact_weight if damage_info != null else 1.0
	_parry_clash_heavy = w_kind == &"heavy_club" or w_weight >= 1.35
	_parry_clash_duration = 0.34 if _parry_clash_heavy else 0.24
	_parry_clash_timer = _parry_clash_duration

	if resources != null and config != null:
		resources.add_tenaga(config.parry_tenaga_reward)
	if damage_info != null and damage_info.source != null and damage_info.source.has_method("apply_stagger") and config != null:
		var stag_mult: float = 1.25 if _parry_clash_heavy else 1.0
		damage_info.source.call("apply_stagger", config.parry_stagger_duration * stag_mult)

	if config != null and owner_body != null:
		var p_dir: int = movement.facing_dir if movement != null else 1
		var push_spd: float = 95.0 if w_kind == &"wood" else (290.0 if _parry_clash_heavy else 160.0)
		var push_dir: int = -p_dir
		if damage_info != null and damage_info.source is Node2D:
			push_dir = -1 if (damage_info.source as Node2D).global_position.x >= owner_body.global_position.x else 1
		owner_body.velocity.x = float(push_dir) * push_spd
		VfxSpawner.spawn_dust_puff(owner_body, owner_body.global_position + Vector2(0.0, 36.0), 8 if _parry_clash_heavy else 4, 150.0)
		var clash_off: Vector2 = Vector2(float(p_dir) * 14.0, -94.0) if _parry_clash_heavy else Vector2(float(p_dir) * 40.0, -76.0)
		VfxSpawner.spawn_parry_clash_burst(owner_body, owner_body.global_position + clash_off, w_kind, w_weight)

		var hs_sec: float = 0.055 if w_kind == &"wood" else (0.11 if _parry_clash_heavy else 0.075)
		EventBus.hit_stop_requested.emit(hs_sec)
		EventBus.camera_shake_requested.emit(config.screen_shake_intensity * (1.7 if _parry_clash_heavy else 1.0), config.screen_shake_duration * (1.3 if _parry_clash_heavy else 1.0))

		var pop_word: String = "TANGKIS BERAT!" if _parry_clash_heavy else ("TANGKIS!" if w_kind == &"wood" else "PARRY!")
		var pop_col: Color = Color(1.0, 0.72, 0.3, 1.0) if _parry_clash_heavy else (Color(1.0, 0.94, 0.62, 1.0) if w_kind == &"wood" else Color(0.92, 0.97, 1.0, 1.0))
		VfxSpawner.spawn_floating_label(owner_body, owner_body.global_position + Vector2(0.0, -56.0), pop_word, pop_col, 22 if _parry_clash_heavy else 19)
	parry_succeeded.emit(damage_info)


## Mematikan semua hitbox serangan sekaligus.
func _deactivate_all_hitboxes() -> void:
	for hitbox: HitboxComponent in [front_hitbox, down_hitbox, heavy_hitbox]:
		if hitbox != null:
			hitbox.deactivate()


## Menyembunyikan seluruh kotak visual ayunan serangan.
func _hide_attack_visuals() -> void:
	if slash_visual != null:
		slash_visual.visible = false
	if pogo_visual != null:
		pogo_visual.visible = false
	if parry_visual != null:
		parry_visual.visible = false
