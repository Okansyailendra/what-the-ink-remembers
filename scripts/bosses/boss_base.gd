class_name BossBase
extends CharacterBody2D
## Kerangka bos generik yang dapat dipakai ulang untuk seluruh bos dan mini-boss lewat BossData.

enum BossState {
	IDLE,
	INTRO,
	ATTACK,
	RECOVER_STAGGER,
	PHASE_TRANSITION,
	FLEE,
	DEFEATED,
}

enum AttackSubState {
	NONE,
	TELEGRAPH,
	ACTIVE,
	RECOVER,
}

signal state_changed(new_state: BossState)
signal phase_changed(phase_number: int, phase_data: BossPhaseData)
signal arena_modifier_requested(phase_number: int, phase_data: BossPhaseData)
signal defeated(boss_data: BossData)
signal fled(boss_data: BossData)

@export var boss_data: BossData
@export var gravity: float = 1550.0
@export var knockback_friction: float = 1600.0
@export var flee_speed: float = 760.0

@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var visual_root: Node2D = $VisualRoot
@onready var body_rect: ColorRect = $VisualRoot/BodyRect
@onready var telegraph_rect: ColorRect = $VisualRoot/TelegraphRect
@onready var weakpoint_rect: ColorRect = $VisualRoot/WeakpointRect
@onready var attack_visual: ColorRect = $VisualRoot/AttackVisual
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var attack_hitbox: HitboxComponent = $VisualRoot/AttackHitbox
@onready var attack_hitbox_shape: CollisionShape2D = $VisualRoot/AttackHitbox/CollisionShape2D
@onready var state_label: Label = $StateLabel
@onready var boss_skeleton: Skeleton2D = get_node_or_null("VisualRoot/BossSkeleton") as Skeleton2D
@onready var bone_hip: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip") as Bone2D
@onready var bone_torso: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/Torso") as Bone2D
@onready var bone_head: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/Torso/Head") as Bone2D
@onready var bone_arm_r: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/Torso/ArmRightUpper") as Bone2D
@onready var bone_arm_r_low: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/Torso/ArmRightUpper/ArmRightLower") as Bone2D
@onready var bone_arm_l: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/Torso/ArmLeftUpper") as Bone2D
@onready var bone_leg_r: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/LegRight") as Bone2D
@onready var bone_leg_l: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/LegLeft") as Bone2D
@onready var bone_weapon: Bone2D = get_node_or_null("VisualRoot/BossSkeleton/Hip/Torso/ArmRightUpper/ArmRightLower/Weapon") as Bone2D

var current_hp: int = 100
var current_phase: int = 1
var current_state: BossState = BossState.IDLE
var is_vulnerable: bool = false

var _attack_sub_state: AttackSubState = AttackSubState.NONE
var _active_pattern: AttackPattern = null
var _active_phase_data: BossPhaseData = null
var _state_timer: float = 0.0
var _facing_dir: int = -1
var _spawn_position: Vector2 = Vector2.ZERO
var _player_ref: Node2D = null
var _has_triggered_p2: bool = false
var _has_triggered_p3: bool = false
var _combo_remaining: int = 0
var _leap_airborne: bool = false
var _leap_min_air_timer: float = 0.0
var _anim_time: float = 0.0
var _boss_base_scale: Vector2 = Vector2(-0.23, 0.23)
var _boss_squash: Vector2 = Vector2.ONE
var _phase_aura: CPUParticles2D = null
var _weakpoint_halo: Sprite2D = null
var _anim_sprite: AnimatedSprite2D = null
var _anim_base_scale: Vector2 = Vector2(0.5, 0.5)
var _use_frame_anim: bool = false
var _ground_shadow: Sprite2D = null


## Menyiapkan konfigurasi awal bos dari BossData tanpa menjalankan encounter sebelum trigger.
func _ready() -> void:
	_spawn_position = global_position
	if boss_data == null:
		boss_data = BossData.new()
	if boss_skeleton != null:
		_boss_base_scale = boss_skeleton.scale
	if hurtbox != null and not hurtbox.damage_received.is_connected(_on_damage_received):
		hurtbox.damage_received.connect(_on_damage_received)
	_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	_setup_phase_aura()
	_setup_weakpoint_halo()
	_setup_frame_animation()
	reset_encounter()


## Membangun AnimatedSprite2D frame-by-frame Boss Oni dari lukisan tangan Edo (menggantikan rig tulang kaku).
func _setup_frame_animation() -> void:
	var frames_dir: String = "res://assets/art/bosses/oni/frames/"
	if boss_data.id != &"boss_01_oni" or not ResourceLoader.exists(frames_dir + "idle_0.png"):
		return
	var sf: SpriteFrames = SpriteFrames.new()
	sf.remove_animation("default")
	var anim_specs: Dictionary = {
		"idle": {"fps": 4.8, "loop": true},
		"smash": {"fps": 8.0, "loop": false},
		"walk": {"fps": 5.2, "loop": true},
		"charge": {"fps": 10.0, "loop": true},
	}
	for anim_name: String in anim_specs.keys():
		if not ResourceLoader.exists("%s%s_0.png" % [frames_dir, anim_name]):
			continue
		var spec: Dictionary = anim_specs[anim_name]
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, float(spec["fps"]))
		sf.set_animation_loop(anim_name, bool(spec["loop"]))
		for i: int in range(4):
			var tex_path: String = "%s%s_%d.png" % [frames_dir, anim_name, i]
			if ResourceLoader.exists(tex_path):
				var tex: Texture2D = load(tex_path) as Texture2D
				if tex != null:
					sf.add_frame(anim_name, tex)

	var anim: AnimatedSprite2D = AnimatedSprite2D.new()
	anim.name = "BossAnim"
	anim.sprite_frames = sf
	anim.flip_h = true # PNG asli menghadap kiri; VisualRoot positif = arah hadap bos
	anim.scale = _anim_base_scale
	# Kaki PNG berada di y=600 (tengah=310, offset=+290); dasar collider bos di y=+84
	anim.position = Vector2(0.0, 84.0 - 290.0 * _anim_base_scale.y)
	anim.play("idle")
	if visual_root != null:
		visual_root.add_child(anim)
	else:
		add_child(anim)
	_anim_sprite = anim
	_use_frame_anim = true

	if boss_skeleton != null:
		boss_skeleton.visible = false
	if telegraph_rect != null:
		telegraph_rect.visible = false
	if attack_visual != null:
		attack_visual.visible = false
	_ground_shadow = VfxSpawner.add_ground_shadow(self, 195.0, 84.0)


## Mengatur ulang HP, fase, posisi, dan visual bos ke kondisi siap sebelum pintu terkunci.
func reset_encounter() -> void:
	global_position = _spawn_position
	velocity = Vector2.ZERO
	visible = true
	current_hp = boss_data.max_hp
	current_phase = 1
	_has_triggered_p2 = false
	_has_triggered_p3 = false
	is_vulnerable = false
	_active_pattern = null
	_attack_sub_state = AttackSubState.NONE
	_combo_remaining = 0
	_leap_airborne = false
	_boss_squash = Vector2.ONE
	_active_phase_data = _find_phase_data(1)
	if _phase_aura != null:
		_phase_aura.emitting = false

	if body_collision != null:
		body_collision.disabled = false
	if hurtbox != null:
		hurtbox.is_invincible = true
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	_hide_combat_visuals()
	_apply_boss_dimensions()
	_set_state(BossState.IDLE)
	EventBus.boss_health_changed.emit(boss_data.id, current_hp, boss_data.max_hp)


## Memulai pertarungan bos saat Player memasuki trigger arena.
func start_encounter() -> void:
	if current_state != BossState.IDLE:
		return
	if _player_ref == null:
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	EventBus.boss_encounter_started.emit(boss_data.id)
	EventBus.boss_health_changed.emit(boss_data.id, current_hp, boss_data.max_hp)
	EventBus.boss_phase_changed.emit(boss_data.id, current_phase)
	_set_state(BossState.INTRO)
	_state_timer = boss_data.intro_duration


## Memproses state machine dan fisika gerak bos setiap frame fisika.
func _physics_process(delta: float) -> void:
	_anim_time += delta
	_update_cutout_animation(delta)
	if current_state == BossState.DEFEATED:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	match current_state:
		BossState.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			move_and_slide()
		BossState.INTRO:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				if hurtbox != null:
					hurtbox.is_invincible = false
				_begin_next_attack()
		BossState.ATTACK:
			_process_attack_state(delta)
		BossState.RECOVER_STAGGER:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				is_vulnerable = false
				if weakpoint_rect != null:
					weakpoint_rect.visible = false
				if _weakpoint_halo != null:
					_weakpoint_halo.visible = false
				_begin_next_attack()
		BossState.PHASE_TRANSITION:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				if hurtbox != null:
					hurtbox.is_invincible = false
				_begin_next_attack()
		BossState.FLEE:
			velocity.x = -float(_facing_dir) * flee_speed
			move_and_slide()
			_state_timer -= delta
			modulate.a = clampf(_state_timer / 0.7, 0.0, 1.0)
			if _state_timer <= 0.0:
				visible = false
				set_physics_process(false)


## Memicu kondisi stagger (dari parry, serangan berat, atau momen terbuka menabrak pilar).
func apply_stagger(duration: float, open_weakpoint: bool = true) -> void:
	if current_state == BossState.DEFEATED or current_state == BossState.FLEE or duration <= 0.0:
		return
	_stop_active_attack()
	is_vulnerable = open_weakpoint
	if weakpoint_rect != null:
		weakpoint_rect.visible = open_weakpoint and boss_skeleton == null
	if _weakpoint_halo != null:
		_weakpoint_halo.visible = open_weakpoint
	if body_rect != null:
		body_rect.color = Color(0.58, 0.58, 0.78, 1.0)
	_set_state(BossState.RECOVER_STAGGER)
	_state_timer = duration


## Memilih pola serangan berikutnya secara berbobot dari fase aktif.
func _begin_next_attack() -> void:
	if current_state == BossState.DEFEATED or current_state == BossState.FLEE:
		return
	_face_player()
	_active_pattern = _pick_weighted_pattern()
	if _active_pattern == null:
		_set_state(BossState.RECOVER_STAGGER)
		_state_timer = boss_data.decision_delay
		return

	_set_state(BossState.ATTACK)
	_attack_sub_state = AttackSubState.TELEGRAPH
	if _combo_remaining <= 0:
		_combo_remaining = maxi(1, _active_pattern.combo_chain_count) - 1
	else:
		_combo_remaining = maxi(0, _combo_remaining - 1)
	var speed_mult: float = _active_phase_data.speed_multiplier if _active_phase_data != null else 1.0
	_state_timer = clampf(_active_pattern.telegraph_duration / maxf(0.1, speed_mult), 0.25, 1.2)
	_boss_squash = Vector2(1.16, 0.86)
	_show_telegraph(_active_pattern)


## Menjalankan siklus TELEGRAPH -> ACTIVE -> RECOVER dalam state ATTACK.
func _process_attack_state(delta: float) -> void:
	match _attack_sub_state:
		AttackSubState.TELEGRAPH:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_attack_active()
		AttackSubState.ACTIVE:
			_process_active_motion(delta)
			if current_state != BossState.ATTACK:
				return
			if _leap_airborne:
				return
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_attack_recover()
		AttackSubState.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				is_vulnerable = false
				if weakpoint_rect != null:
					weakpoint_rect.visible = false
				if _weakpoint_halo != null:
					_weakpoint_halo.visible = false
				_begin_next_attack()


## Mengaktifkan hitbox serangan atau menembakkan proyektil pooled sesuai pola.
func _enter_attack_active() -> void:
	if _active_pattern == null:
		_begin_next_attack()
		return
	_attack_sub_state = AttackSubState.ACTIVE
	if telegraph_rect != null:
		telegraph_rect.visible = false

	var damage_info: DamageInfo = _build_pattern_damage_info(_active_pattern)
	_leap_airborne = false
	if _active_pattern.attack_kind == AttackPattern.AttackKind.PROJECTILE:
		_spawn_pattern_projectiles(damage_info)
		_state_timer = _active_pattern.active_duration
	elif _active_pattern.attack_kind == AttackPattern.AttackKind.LEAP_SLAM:
		var dir_x: float = float(_facing_dir)
		if _player_ref != null:
			var dist_x: float = clampf(absf(_player_ref.global_position.x - global_position.x), 140.0, 520.0)
			velocity.x = dir_x * dist_x * 1.1
		else:
			velocity.x = dir_x * _active_pattern.leap_velocity.x
		velocity.y = _active_pattern.leap_velocity.y
		_leap_airborne = true
		_leap_min_air_timer = 0.14
		_boss_squash = Vector2(0.76, 1.28)
		VfxSpawner.spawn_dust_puff(self, global_position + Vector2(0.0, boss_data.body_size.y * 0.5), 10, 180.0)
		_state_timer = _active_pattern.active_duration
	else:
		_configure_melee_hitbox(_active_pattern)
		if attack_hitbox != null:
			attack_hitbox.activate(damage_info)
		_boss_squash = Vector2(1.24, 0.82)
		_trigger_boss_slash_visual(_active_pattern)
		_state_timer = _active_pattern.active_duration


## Menggerakkan bos selama fase ACTIVE (CHARGE_DASH, LEAP_SLAM) dan cek tabrak pilar.
func _process_active_motion(delta: float) -> void:
	if _active_pattern != null and _active_pattern.attack_kind == AttackPattern.AttackKind.LEAP_SLAM:
		move_and_slide()
		if _leap_airborne:
			_leap_min_air_timer = maxf(0.0, _leap_min_air_timer - delta)
			if _leap_min_air_timer <= 0.0 and is_on_floor():
				_leap_airborne = false
				velocity.x = 0.0
				_boss_squash = Vector2(1.36, 0.7)
				_configure_melee_hitbox(_active_pattern)
				if attack_hitbox != null:
					attack_hitbox.activate(_build_pattern_damage_info(_active_pattern))
				_trigger_boss_slash_visual(_active_pattern)
				VfxSpawner.spawn_slam_shockwave(self, global_position + Vector2(0.0, boss_data.body_size.y * 0.5))
				EventBus.camera_shake_requested.emit(13.0, 0.28)
				_state_timer = _active_pattern.active_duration
		else:
			velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
	elif _active_pattern != null and _active_pattern.attack_kind == AttackPattern.AttackKind.CHARGE_DASH:
		var speed_mult: float = _active_phase_data.speed_multiplier if _active_phase_data != null else 1.0
		velocity.x = float(_facing_dir) * _active_pattern.move_speed * speed_mult
		move_and_slide()
		if _active_pattern.triggers_vulnerability_on_wall and _check_pillar_or_wall_crash():
			_boss_squash = Vector2(0.72, 1.28)
			VfxSpawner.spawn_hit_burst(self, global_position + Vector2(float(_facing_dir) * 48.0, 0.0), Color(1.0, 0.72, 0.28, 1.0), 18)
			VfxSpawner.spawn_dust_puff(self, global_position + Vector2(float(_facing_dir) * 42.0, 35.0), 10, 200.0)
			apply_stagger(boss_data.weakness_stagger_duration, true)
			return
	else:
		velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
		move_and_slide()


## Menutup hitbox dan masuk ke jeda pemulihan (atau lanjut ke rantai kombo Fase 3).
func _enter_attack_recover() -> void:
	_attack_sub_state = AttackSubState.RECOVER
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if attack_visual != null:
		attack_visual.visible = false
	var rec_mult: float = _active_phase_data.recover_multiplier if _active_phase_data != null else 1.0
	if _combo_remaining > 0:
		_state_timer = 0.16
	else:
		_state_timer = maxf(0.15, _active_pattern.recover_duration * rec_mult) if _active_pattern != null else boss_data.decision_delay

	if _active_pattern != null and _active_pattern.opens_weakpoint_on_recover:
		is_vulnerable = true
		if weakpoint_rect != null:
			weakpoint_rect.visible = boss_skeleton == null
		if _weakpoint_halo != null:
			_weakpoint_halo.visible = true


## Menghentikan serangan dan menyembunyikan visual telegraf/ayunan.
func _stop_active_attack() -> void:
	_attack_sub_state = AttackSubState.NONE
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	_hide_combat_visuals()


## Memeriksa apakah bos menabrak pilar arena atau dinding saat melakukan serangan charge.
func _check_pillar_or_wall_crash() -> bool:
	for i: int in range(get_slide_collision_count()):
		var collision: KinematicCollision2D = get_slide_collision(i)
		var collider: Object = collision.get_collider()
		if collider is ArenaPillar:
			(collider as ArenaPillar).on_boss_crashed()
			return true
		if absf(collision.get_normal().x) > 0.7:
			return true
	return false


## Menerima damage dari Player, menghitung momen terbuka, memicu fase, mini-boss flee, atau kekalahan.
func _on_damage_received(damage_info: DamageInfo) -> void:
	if current_state in [BossState.IDLE, BossState.INTRO, BossState.PHASE_TRANSITION, BossState.FLEE, BossState.DEFEATED]:
		return

	var final_damage: int = damage_info.amount
	if is_vulnerable:
		final_damage = roundi(float(final_damage) * boss_data.weakness_damage_multiplier)

	current_hp = maxi(0, current_hp - final_damage)
	velocity.x = damage_info.knockback.x * 0.25
	_boss_squash = Vector2(0.86, 1.15)
	VfxSpawner.spawn_hit_burst(self, global_position, Color(1.0, 0.88, 0.35, 1.0) if is_vulnerable else Color(0.95, 0.36, 0.24, 1.0), 10)

	var num_color: Color = Color(1.0, 0.9, 0.25, 1.0) if is_vulnerable else Color(1.0, 0.95, 0.9, 1.0)
	EventBus.damage_number_requested.emit(global_position + Vector2(0.0, -boss_data.body_size.y * 0.65), final_damage, num_color)
	EventBus.boss_health_changed.emit(boss_data.id, current_hp, boss_data.max_hp)

	# Dukungan Mini-Boss: kabur di ambang HP tertentu tanpa mati
	var hp_ratio: float = float(current_hp) / float(maxi(1, boss_data.max_hp))
	if boss_data.is_mini_boss and current_hp > 0 and hp_ratio <= boss_data.flee_hp_ratio:
		_trigger_mini_boss_flee()
		return

	if current_hp <= 0:
		_trigger_defeated()
		return

	if _try_advance_phase(hp_ratio):
		return

	if damage_info.stagger_duration > 0.0 and current_state != BossState.RECOVER_STAGGER:
		apply_stagger(damage_info.stagger_duration, boss_data.weakness_type == BossData.WeaknessType.GLOWING_WEAKPOINT)


## Memicu pergantian ke Fase 2 (<= 66%) dan Fase 3 (<= 33%) secara otomatis.
func _try_advance_phase(hp_ratio: float) -> bool:
	var target_phase: int = current_phase
	if hp_ratio <= 0.33 and not _has_triggered_p3:
		_has_triggered_p3 = true
		_has_triggered_p2 = true
		target_phase = 3
	elif hp_ratio <= 0.66 and not _has_triggered_p2:
		_has_triggered_p2 = true
		target_phase = 2

	if target_phase == current_phase:
		return false

	current_phase = target_phase
	_active_phase_data = _find_phase_data(current_phase)
	_stop_active_attack()
	is_vulnerable = false
	if hurtbox != null:
		hurtbox.is_invincible = true
	if body_rect != null:
		body_rect.color = Color(0.95, 0.45, 0.2, 1.0)

	_set_state(BossState.PHASE_TRANSITION)
	_state_timer = _active_phase_data.transition_duration if _active_phase_data != null else 0.9
	phase_changed.emit(current_phase, _active_phase_data)
	arena_modifier_requested.emit(current_phase, _active_phase_data)
	EventBus.boss_phase_changed.emit(boss_data.id, current_phase)
	EventBus.camera_shake_requested.emit(11.0, 0.28)
	return true


## Menjalankan perilaku kabur untuk mini-boss agar alur penebusan tidak terkunci.
func _trigger_mini_boss_flee() -> void:
	_stop_active_attack()
	is_vulnerable = false
	if hurtbox != null:
		hurtbox.is_invincible = true
	if body_collision != null:
		body_collision.set_deferred("disabled", true)
	_set_state(BossState.FLEE)
	_state_timer = 0.7
	fled.emit(boss_data)
	EventBus.boss_fled.emit(boss_data.id)
	EventBus.boss_encounter_finished.emit(boss_data.id)


## Menjalankan urutan kemenangan bos dan menyerahkan seluruh reward lewat BossData.
func _trigger_defeated() -> void:
	_stop_active_attack()
	is_vulnerable = false
	if hurtbox != null:
		hurtbox.is_invincible = true
	if body_collision != null:
		body_collision.set_deferred("disabled", true)
	if body_rect != null:
		body_rect.color = Color(0.28, 0.26, 0.28, 0.55)
	_set_state(BossState.DEFEATED)

	GameState.apply_boss_victory_rewards(boss_data)
	defeated.emit(boss_data)
	EventBus.boss_encounter_finished.emit(boss_data.id)


## Memilih pola serangan secara acak berbobot dari fase aktif.
func _pick_weighted_pattern() -> AttackPattern:
	var candidates: Array[AttackPattern] = []
	if _active_phase_data != null:
		for p: AttackPattern in _active_phase_data.patterns:
			if p != null and current_phase >= p.min_phase and current_phase <= p.max_phase:
				candidates.append(p)
	if candidates.is_empty():
		for phase: BossPhaseData in boss_data.phases:
			if phase == null:
				continue
			for p: AttackPattern in phase.patterns:
				if p != null and current_phase >= p.min_phase and current_phase <= p.max_phase:
					candidates.append(p)
	if candidates.is_empty():
		return null

	var total_weight: float = 0.0
	for p: AttackPattern in candidates:
		total_weight += maxf(0.01, p.selection_weight)

	var roll: float = randf() * total_weight
	var accum: float = 0.0
	for p: AttackPattern in candidates:
		accum += maxf(0.01, p.selection_weight)
		if roll <= accum:
			return p
	return candidates[0]


## Mencari BossPhaseData yang sesuai dengan nomor fase saat ini.
func _find_phase_data(phase_num: int) -> BossPhaseData:
	for phase: BossPhaseData in boss_data.phases:
		if phase != null and phase.phase_number == phase_num:
			return phase
	if not boss_data.phases.is_empty():
		return boss_data.phases[mini(phase_num - 1, boss_data.phases.size() - 1)]
	return null


## Membangun DamageInfo sesuai tipe telegraf pada AttackPattern.
func _build_pattern_damage_info(pattern: AttackPattern) -> DamageInfo:
	var atk_type: DamageInfo.AttackType = DamageInfo.AttackType.NORMAL
	var is_parryable: bool = false
	var is_unblockable: bool = false
	match pattern.telegraph_type:
		AttackPattern.TelegraphType.RED:
			atk_type = DamageInfo.AttackType.RED
			is_unblockable = true
		AttackPattern.TelegraphType.GOLD:
			atk_type = DamageInfo.AttackType.GOLD
			is_parryable = true
		AttackPattern.TelegraphType.INDIGO:
			atk_type = DamageInfo.AttackType.INDIGO
			is_parryable = true

	var kb: Vector2 = Vector2(float(_facing_dir) * pattern.knockback.x, pattern.knockback.y)
	var w_kind: StringName = &"magic" if atk_type == DamageInfo.AttackType.INDIGO else &"heavy_club"
	var w_weight: float = 0.85 if atk_type == DamageInfo.AttackType.INDIGO else 1.6
	return DamageInfo.create(pattern.damage, atk_type, self, kb, is_parryable, is_unblockable, 0.0, 0.07, false, w_kind, w_weight)


## Mengirim permintaan spawn proyektil ke ProjectilePool via EventBus.
func _spawn_pattern_projectiles(damage_info: DamageInfo) -> void:
	if _active_pattern == null:
		return
	var origin: Vector2 = global_position + Vector2(float(_facing_dir) * (boss_data.body_size.x * 0.6), -12.0)
	var base_dir: Vector2 = Vector2(float(_facing_dir), 0.0)
	if _player_ref != null:
		base_dir = (_player_ref.global_position - origin).normalized()

	var count: int = maxi(1, _active_pattern.projectile_count)
	var spread_rad: float = deg_to_rad(_active_pattern.projectile_spread_deg)
	var color: Color = _get_telegraph_color(_active_pattern.telegraph_type, 1.0)
	for i: int in range(count):
		var offset_idx: float = float(i) - float(count - 1) * 0.5
		var dir: Vector2 = base_dir.rotated(offset_idx * spread_rad)
		EventBus.projectile_requested.emit(origin, dir, _active_pattern.projectile_speed, damage_info, color)


## Menyesuaikan ukuran dan posisi AttackHitbox serta AttackVisual dengan pola aktif.
func _configure_melee_hitbox(pattern: AttackPattern) -> void:
	if attack_hitbox_shape != null:
		var rect_shape: RectangleShape2D = attack_hitbox_shape.shape as RectangleShape2D
		if rect_shape == null:
			rect_shape = RectangleShape2D.new()
			attack_hitbox_shape.shape = rect_shape
		rect_shape.size = pattern.hitbox_size
		attack_hitbox_shape.position = pattern.hitbox_offset
	if attack_visual != null:
		attack_visual.size = pattern.hitbox_size
		attack_visual.position = pattern.hitbox_offset - pattern.hitbox_size * 0.5


## Menampilkan penanda telegraf berwarna (halo kedip jika frame animasi aktif, kotak warna untuk greybox).
func _show_telegraph(pattern: AttackPattern) -> void:
	var color: Color = _get_telegraph_color(pattern.telegraph_type, 1.0)
	if telegraph_rect != null:
		telegraph_rect.color = color
		telegraph_rect.visible = not _use_frame_anim
	if body_rect != null:
		body_rect.color = boss_data.body_color.lerp(color, 0.38)


## Mengonversi kode enum telegraf ke warna yang konsisten dengan GDD.
func _get_telegraph_color(t_type: AttackPattern.TelegraphType, alpha: float) -> Color:
	match t_type:
		AttackPattern.TelegraphType.RED:
			return Color(0.95, 0.22, 0.22, alpha)
		AttackPattern.TelegraphType.GOLD:
			return Color(1.0, 0.85, 0.22, alpha)
		AttackPattern.TelegraphType.INDIGO:
			return Color(0.28, 0.45, 0.96, alpha)
	return Color(1.0, 1.0, 1.0, alpha)


## Mengarahkan hadap bos menuju posisi Player.
func _face_player() -> void:
	if _player_ref == null:
		return
	_facing_dir = 1 if _player_ref.global_position.x >= global_position.x else -1
	if visual_root != null:
		visual_root.scale.x = float(_facing_dir)


## Menyesuaikan ukuran visual kotak bos dan collider dari BossData.
func _apply_boss_dimensions() -> void:
	if boss_skeleton != null:
		if body_rect != null:
			body_rect.visible = false
		boss_skeleton.modulate = Color.WHITE
		if body_collision != null:
			var s: RectangleShape2D = body_collision.shape as RectangleShape2D
			if s == null:
				s = RectangleShape2D.new()
				body_collision.shape = s
			s.size = boss_data.body_size
		return
	var sz: Vector2 = boss_data.body_size
	if body_rect != null:
		body_rect.size = sz
		body_rect.position = Vector2(-sz.x * 0.5, -sz.y * 0.5)
		body_rect.color = boss_data.body_color
	if body_collision != null:
		var shape: RectangleShape2D = body_collision.shape as RectangleShape2D
		if shape == null:
			shape = RectangleShape2D.new()
			body_collision.shape = shape
		shape.size = sz


## Menyembunyikan seluruh penanda visual tempur bos.
func _hide_combat_visuals() -> void:
	if telegraph_rect != null:
		telegraph_rect.visible = false
	if weakpoint_rect != null:
		weakpoint_rect.visible = false
	if _weakpoint_halo != null:
		_weakpoint_halo.visible = false
	if attack_visual != null:
		attack_visual.visible = false
	if _anim_sprite != null:
		_anim_sprite.modulate = Color.WHITE
	elif boss_skeleton != null:
		boss_skeleton.modulate = Color.WHITE
	elif body_rect != null and boss_data != null:
		body_rect.color = boss_data.body_color


## Menyiapkan aura partikel bara api yang menyala pada Fase 2 dan Fase 3.
func _setup_phase_aura() -> void:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.name = "PhaseEmberAura"
	p.emitting = false
	p.amount = 28
	p.lifetime = 0.9
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(56.0, 72.0)
	p.direction = Vector2(0.0, -1.0)
	p.spread = 32.0
	p.initial_velocity_min = 45.0
	p.initial_velocity_max = 115.0
	p.gravity = Vector2(0.0, -40.0)
	p.scale_amount_min = 3.5
	p.scale_amount_max = 7.5
	p.z_index = -1
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.72, 0.25, 0.9))
	grad.set_color(1, Color(0.92, 0.22, 0.14, 0.0))
	p.color_ramp = grad
	add_child(p)
	_phase_aura = p


## Menyiapkan halo cahaya emas-giok lembut sebagai penanda titik lemah bos saat stagger.
func _setup_weakpoint_halo() -> void:
	if boss_skeleton == null:
		return
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 160
	tex.height = 160
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.92, 0.55, 0.9))
	grad.add_point(0.45, Color(0.42, 0.95, 0.85, 0.45))
	grad.set_color(grad.get_point_count() - 1, Color(0.42, 0.95, 0.85, 0.0))
	tex.gradient = grad
	var halo: Sprite2D = Sprite2D.new()
	halo.name = "WeakpointHalo"
	halo.texture = tex
	halo.position = Vector2(0.0, -18.0)
	halo.visible = false
	halo.z_index = 4
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = mat
	if visual_root != null:
		visual_root.add_child(halo)
	else:
		add_child(halo)
	_weakpoint_halo = halo


## Memicu sapuan tebasan dinamis (dilewati saat BossAnim aktif karena frame smash sudah membawa smear kanabo asli).
func _trigger_boss_slash_visual(pattern: AttackPattern) -> void:
	if _use_frame_anim or attack_visual == null:
		return
	var col: Color = _get_telegraph_color(pattern.telegraph_type, 0.72)
	attack_visual.color = col
	attack_visual.visible = true
	var slash_spr: Sprite2D = attack_visual.get_node_or_null("SwingSlash") as Sprite2D
	if slash_spr != null:
		VfxSpawner.animate_slash_sweep(self, slash_spr, Vector2(0.38, 0.44), -0.65, 0.52, col, pattern.active_duration + 0.1)


## Menganimasikan rig Skeleton2D bos dengan anticipation, overshoot, squash-stretch, dan aura fase.
func _update_cutout_animation(delta: float) -> void:
	if _phase_aura != null:
		_phase_aura.emitting = current_phase >= 2 and current_state != BossState.DEFEATED and current_state != BossState.IDLE
	if _weakpoint_halo != null and _weakpoint_halo.visible:
		var wp_pulse: float = 0.88 + 0.18 * sin(_anim_time * 12.0)
		_weakpoint_halo.scale = Vector2(wp_pulse, wp_pulse)
		_weakpoint_halo.modulate.a = 0.72 + 0.28 * sin(_anim_time * 12.0)
	if _use_frame_anim and _anim_sprite != null:
		_update_boss_frame_animation(delta)
		return
	if boss_skeleton == null or bone_hip == null:
		return

	var blend: float = clampf(delta * 14.0, 0.0, 1.0)
	var hip_y: float = 0.0
	var torso_rot: float = 0.0
	var head_rot: float = 0.0
	var arm_r_rot: float = 0.0
	var arm_r_low_rot: float = 0.0
	var arm_l_rot: float = 0.0
	var leg_r_rot: float = 0.0
	var leg_l_rot: float = 0.0
	var weapon_rot: float = 0.0

	if current_state == BossState.DEFEATED:
		hip_y = 145.0
		torso_rot = -0.38
		head_rot = -0.28
		arm_r_rot = 0.55
		weapon_rot = 0.65
		boss_skeleton.modulate = Color(0.42, 0.4, 0.42, 0.65)
	elif current_state == BossState.RECOVER_STAGGER:
		hip_y = 42.0
		torso_rot = -0.2 + sin(_anim_time * 9.0) * 0.06
		head_rot = -0.26 + sin(_anim_time * 15.0) * 0.18
		arm_r_rot = 0.62
		arm_l_rot = -0.52
		boss_skeleton.modulate = Color(0.75, 0.88, 1.0, 1.0) if is_vulnerable else Color.WHITE
	elif current_state == BossState.PHASE_TRANSITION:
		hip_y = -24.0
		torso_rot = 0.22 + sin(_anim_time * 24.0) * 0.05
		head_rot = 0.3
		arm_r_rot = 1.38
		arm_l_rot = -1.25
		var pulse: float = 0.5 + 0.5 * sin(_anim_time * 20.0)
		boss_skeleton.modulate = Color(1.0, 0.65 + pulse * 0.25, 0.35, 1.0)
	elif current_state == BossState.ATTACK:
		if _attack_sub_state == AttackSubState.TELEGRAPH:
			hip_y = 32.0
			torso_rot = 0.26 + sin(_anim_time * 36.0) * 0.04
			arm_r_rot = 1.28
			arm_r_low_rot = 0.52
			weapon_rot = 0.42
			arm_l_rot = -0.62
			if _active_pattern != null:
				var c: Color = _get_telegraph_color(_active_pattern.telegraph_type, 1.0)
				var p: float = 0.25 + 0.35 * (0.5 + 0.5 * sin(_anim_time * 26.0))
				boss_skeleton.modulate = Color.WHITE.lerp(c, p)
		elif _attack_sub_state == AttackSubState.ACTIVE:
			boss_skeleton.modulate = Color.WHITE
			if _active_pattern != null and _active_pattern.attack_kind == AttackPattern.AttackKind.CHARGE_DASH:
				var stride: float = sin(_anim_time * 22.0)
				hip_y = 20.0 + absf(cos(_anim_time * 22.0)) * -20.0
				torso_rot = -0.34
				head_rot = 0.18
				arm_r_rot = -0.95
				arm_l_rot = 0.72
				leg_r_rot = stride * 0.62
				leg_l_rot = -stride * 0.62
			elif _leap_airborne:
				hip_y = -32.0
				torso_rot = 0.22
				arm_r_rot = 1.42
				arm_l_rot = -0.88
				leg_r_rot = -0.42
				leg_l_rot = 0.42
			else:
				hip_y = 28.0
				torso_rot = -0.38
				arm_r_rot = -1.28
				arm_r_low_rot = -0.52
				weapon_rot = -0.68
				arm_l_rot = 0.48
		else:
			boss_skeleton.modulate = Color.WHITE
			hip_y = 10.0 + sin(_anim_time * 3.5) * 6.0
	else:
		var breath: float = sin(_anim_time * 2.5)
		hip_y = breath * 10.0
		torso_rot = breath * 0.035
		head_rot = -breath * 0.045
		arm_r_rot = breath * 0.06
		arm_l_rot = -breath * 0.06
		boss_skeleton.modulate = Color.WHITE

	bone_hip.position.y = lerpf(bone_hip.position.y, hip_y, blend)
	if bone_torso != null:
		bone_torso.rotation = lerpf(bone_torso.rotation, torso_rot, blend)
	if bone_head != null:
		bone_head.rotation = lerpf(bone_head.rotation, head_rot, blend)
	if bone_arm_r != null:
		bone_arm_r.rotation = lerpf(bone_arm_r.rotation, arm_r_rot, blend)
	if bone_arm_r_low != null:
		bone_arm_r_low.rotation = lerpf(bone_arm_r_low.rotation, arm_r_low_rot, blend)
	if bone_arm_l != null:
		bone_arm_l.rotation = lerpf(bone_arm_l.rotation, arm_l_rot, blend)
	if bone_leg_r != null:
		bone_leg_r.rotation = lerpf(bone_leg_r.rotation, leg_r_rot, blend)
	if bone_leg_l != null:
		bone_leg_l.rotation = lerpf(bone_leg_l.rotation, leg_l_rot, blend)
	if bone_weapon != null:
		bone_weapon.rotation = lerpf(bone_weapon.rotation, weapon_rot, blend)

	_boss_squash = _boss_squash.lerp(Vector2.ONE, clampf(delta * 11.0, 0.0, 1.0))
	boss_skeleton.scale = Vector2(_boss_base_scale.x * _boss_squash.x, _boss_base_scale.y * _boss_squash.y)


## Menjalankan animasi sprite frame-by-frame Boss Oni (idle bernapas & ayunan kanabo 4-frame sinkron).
func _update_boss_frame_animation(delta: float) -> void:
	if current_state == BossState.DEFEATED:
		_anim_sprite.animation = &"smash"
		_anim_sprite.pause()
		_anim_sprite.frame = 2
		_anim_sprite.modulate = Color(0.45, 0.4, 0.42, 0.65)
	elif current_state == BossState.RECOVER_STAGGER:
		_anim_sprite.animation = &"smash"
		_anim_sprite.pause()
		_anim_sprite.frame = 2
		_anim_sprite.modulate = Color(0.76, 0.9, 1.0, 1.0) if is_vulnerable else Color.WHITE
	elif current_state == BossState.PHASE_TRANSITION:
		_anim_sprite.animation = &"smash"
		_anim_sprite.pause()
		_anim_sprite.frame = 0
		var pulse: float = 0.5 + 0.5 * sin(_anim_time * 22.0)
		_anim_sprite.modulate = Color(1.0, 0.55 + pulse * 0.35, 0.28, 1.0)
	elif current_state == BossState.FLEE and _anim_sprite.sprite_frames.has_animation(&"charge"):
		_anim_sprite.modulate = Color.WHITE
		if _anim_sprite.animation != &"charge" or not _anim_sprite.is_playing():
			_anim_sprite.play(&"charge")
	elif current_state == BossState.ATTACK:
		if _attack_sub_state == AttackSubState.TELEGRAPH:
			_anim_sprite.animation = &"smash"
			_anim_sprite.pause()
			_anim_sprite.frame = 0
			if _active_pattern != null:
				var c: Color = _get_telegraph_color(_active_pattern.telegraph_type, 1.0)
				var p: float = 0.25 + 0.35 * (0.5 + 0.5 * sin(_anim_time * 26.0))
				_anim_sprite.modulate = Color.WHITE.lerp(c, p)
		elif _attack_sub_state == AttackSubState.ACTIVE:
			_anim_sprite.modulate = Color.WHITE
			if _active_pattern != null and _active_pattern.attack_kind == AttackPattern.AttackKind.CHARGE_DASH and _anim_sprite.sprite_frames.has_animation(&"charge"):
				if _anim_sprite.animation != &"charge" or not _anim_sprite.is_playing():
					_anim_sprite.play(&"charge")
			else:
				_anim_sprite.animation = &"smash"
				_anim_sprite.pause()
				if _leap_airborne:
					_anim_sprite.frame = 0
				elif _state_timer > 0.09:
					_anim_sprite.frame = 1
				else:
					_anim_sprite.frame = 2
		else:
			_anim_sprite.modulate = Color.WHITE
			_anim_sprite.animation = &"smash"
			_anim_sprite.pause()
			_anim_sprite.frame = 3
	elif absf(velocity.x) > 35.0 and is_on_floor() and _anim_sprite.sprite_frames.has_animation(&"walk"):
		_anim_sprite.modulate = Color(0.98, 0.92, 0.86, 1.0)
		if _anim_sprite.animation != &"walk" or not _anim_sprite.is_playing():
			_anim_sprite.play(&"walk")
	else:
		_anim_sprite.modulate = Color(0.98, 0.92, 0.86, 1.0)
		if _anim_sprite.animation != &"idle" or not _anim_sprite.is_playing():
			_anim_sprite.play(&"idle")

	_boss_squash = _boss_squash.lerp(Vector2.ONE, clampf(delta * 12.0, 0.0, 1.0))
	_anim_sprite.scale = Vector2(_anim_base_scale.x * _boss_squash.x, _anim_base_scale.y * _boss_squash.y)
	_anim_sprite.position.y = 84.0 - 290.0 * _anim_sprite.scale.y
	if _ground_shadow != null:
		_ground_shadow.visible = is_on_floor() or not _leap_airborne


## Mengubah state aktif dan memperbarui label debug di atas bos.
func _set_state(new_state: BossState) -> void:
	current_state = new_state
	state_changed.emit(new_state)
	if state_label == null:
		return
	match new_state:
		BossState.IDLE:
			state_label.text = "%s [IDLE]" % boss_data.display_name
		BossState.INTRO:
			state_label.text = "%s [INTRO]" % boss_data.display_name
		BossState.ATTACK:
			var p_name: String = _active_pattern.display_name if _active_pattern != null else "ATTACK"
			state_label.text = "F%d: %s" % [current_phase, p_name]
		BossState.RECOVER_STAGGER:
			state_label.text = "TERBUKA / STAGGER!" if is_vulnerable else "STAGGER"
		BossState.PHASE_TRANSITION:
			state_label.text = "TRANSISI FASE %d!" % current_phase
		BossState.FLEE:
			state_label.text = "MINI-BOSS KABUR!"
		BossState.DEFEATED:
			state_label.text = "KALAH!"
