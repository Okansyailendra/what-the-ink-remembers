class_name Player
extends CharacterBody2D
## Koordinator utama Player yang menyatukan gerak, tempur Samurai 3-fase, rig cut-out dinamis, selendang, dan trail bilah.

@export var config: PlayerConfig

@onready var movement: PlayerMovement = $PlayerMovement
@onready var combat: PlayerCombat = $PlayerCombat
@onready var health: PlayerHealth = $PlayerHealth
@onready var resources: PlayerResources = $PlayerResources

@onready var visual_root: Node2D = $VisualRoot
@onready var body_rect: ColorRect = $VisualRoot/BodyRect
@onready var player_skeleton: Skeleton2D = get_node_or_null("VisualRoot/PlayerSkeleton") as Skeleton2D
@onready var bone_hip: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip") as Bone2D
@onready var bone_torso: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/Torso") as Bone2D
@onready var bone_head: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/Torso/Head") as Bone2D
@onready var bone_arm_right: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/Torso/ArmRight") as Bone2D
@onready var bone_arm_left: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/Torso/ArmLeft") as Bone2D
@onready var bone_leg_front: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/LegFront") as Bone2D
@onready var bone_leg_back: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/LegBack") as Bone2D
@onready var bone_katana: Bone2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/Torso/ArmRight/Katana") as Bone2D
@onready var arm_right_sprite: Sprite2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/Torso/ArmRight/ArmRightSprite") as Sprite2D
@onready var katana_sprite: Sprite2D = get_node_or_null("VisualRoot/PlayerSkeleton/Hip/Torso/ArmRight/Katana/KatanaSprite") as Sprite2D
@onready var facing_indicator: ColorRect = $VisualRoot/FacingIndicator

const TEX_ARM_YOKAI: Texture2D = preload("res://assets/art/player/player_arm_right_yokai.png")
const TEX_ARM_HUMAN: Texture2D = preload("res://assets/art/player/player_arm_right_human.png")
const TEX_SLASH_GHOST: Texture2D = preload("res://assets/art/player/player_torso.png")
const BASE_RIG_SCALE: Vector2 = Vector2(0.165, 0.165)

@onready var slash_visual: ColorRect = $VisualRoot/SlashVisual
@onready var pogo_visual: ColorRect = $VisualRoot/PogoVisual
@onready var parry_visual: ColorRect = $VisualRoot/ParryVisual

@onready var front_hitbox: HitboxComponent = $VisualRoot/FrontHitbox
@onready var down_hitbox: HitboxComponent = $VisualRoot/DownHitbox
@onready var heavy_hitbox: HitboxComponent = $VisualRoot/HeavyHitbox
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var camera: Camera2D = $Camera2D

var _spawn_position: Vector2 = Vector2.ZERO
var _last_reported_state: String = ""
var _shake_intensity: float = 0.0
var _shake_timer: float = 0.0
var _shake_duration_total: float = 0.1
var _hit_stop_active: bool = false
var _anim_time: float = 0.0
var _squash_scale: Vector2 = Vector2.ONE
var _was_on_floor_visual: bool = true
var _last_air_vel_y: float = 0.0
var _last_facing_dir: int = 1
var _dash_ghost_timer: float = 0.0
var _run_dust_timer: float = 0.0

const FRAMES_CHIMERA_DIR: String = "res://assets/art/player/frames_chimera/"
const FRAMES_HUMAN_DIR: String = "res://assets/art/player/frames_human_final/"
const FRAMES_FALLBACK_DIR: String = "res://assets/art/player/frames/"
const CHIMERA_BASE_SCALE: Vector2 = Vector2(0.29, 0.29)
const CHIMERA_FOOT_OFFSET_Y: float = 272.0
const HUMAN_BASE_SCALE: Vector2 = Vector2(0.35, 0.35)
const HUMAN_FOOT_OFFSET_Y: float = 224.0

var _anim_sprite: AnimatedSprite2D = null
var _anim_base_scale: Vector2 = CHIMERA_BASE_SCALE
var _anim_foot_offset_y: float = CHIMERA_FOOT_OFFSET_Y
var _active_frames_dir: String = ""
var _ground_shadow: Sprite2D = null
var _use_frame_anim: bool = false
var _last_attack_frame_played: int = -1
var _yokai_aura: CPUParticles2D = null


## Menginisialisasi seluruh komponen Player, selendang tinta, trail bilah, dan sinyal efek global.
func _ready() -> void:
	_spawn_position = global_position
	if config == null:
		config = PlayerConfig.new()

	health.setup(self, config, hurtbox)
	resources.setup(self, config, health)
	movement.setup(self, config, health)
	combat.setup(
		self,
		config,
		movement,
		resources,
		front_hitbox,
		down_hitbox,
		heavy_hitbox,
		hurtbox,
		slash_visual,
		pogo_visual,
		parry_visual
	)

	health.damaged.connect(_on_health_damaged)
	health.died.connect(_on_health_died)
	combat.attack_phase_changed.connect(_on_attack_phase_changed)
	EventBus.hit_stop_requested.connect(_on_hit_stop_requested)
	EventBus.camera_shake_requested.connect(_on_camera_shake_requested)
	EventBus.body_part_restored.connect(_on_body_part_or_mode_changed)
	EventBus.mode_switched.connect(_on_body_part_or_mode_changed)
	BodyPartManager.part_pin_changed.connect(_on_body_part_or_mode_changed)
	movement.dash_started.connect(_on_dash_started)

	_setup_frame_animation()
	_setup_yokai_curse_overlay()
	_refresh_body_part_sprites()
	_emit_state_if_changed()


## Membuat aura bara tinta kutukan yang selalu presisi di semua pose animasi (tanpa polygon wajah/kepala yang geser).
func _setup_yokai_curse_overlay() -> void:
	var aura: CPUParticles2D = CPUParticles2D.new()
	aura.name = "YokaiCurseAura"
	aura.position = Vector2(0.0, -14.0)
	aura.amount = 18
	aura.lifetime = 0.85
	aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	aura.emission_rect_extents = Vector2(20.0, 34.0)
	aura.direction = Vector2(0.0, -1.0)
	aura.spread = 32.0
	aura.initial_velocity_min = 20.0
	aura.initial_velocity_max = 58.0
	aura.gravity = Vector2(0.0, -28.0)
	aura.scale_amount_min = 2.8
	aura.scale_amount_max = 5.5
	aura.z_index = -1
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.95, 0.26, 0.2, 0.72))
	grad.set_color(1, Color(0.14, 0.08, 0.1, 0.0))
	aura.color_ramp = grad
	add_child(aura)
	_yokai_aura = aura
	_refresh_yokai_curse_overlay()


## Memperbarui kepadatan aura kutukan berdasarkan status bagian tubuh dan mode aktif.
func _refresh_yokai_curse_overlay() -> void:
	var restored: Array[StringName] = GameState.restored_body_parts
	if _yokai_aura != null:
		var heart_cursed: bool = not (&"heart" in restored) or BodyPartManager.is_yokai_mode
		_yokai_aura.emitting = heart_cursed
		_yokai_aura.amount = 30 if BodyPartManager.is_yokai_mode else 16


## Memilih folder sprite sesuai progres pemulihan tubuh (0-9 = Chimera Yokai, 10/10 = Manusia Akhir).
func _resolve_active_frames_config() -> Dictionary:
	var all_restored: bool = GameState.restored_body_parts.size() >= 10
	if all_restored and ResourceLoader.exists(FRAMES_HUMAN_DIR + "idle_0.png"):
		return {
			"dir": FRAMES_HUMAN_DIR,
			"scale": HUMAN_BASE_SCALE,
			"foot_offset_y": HUMAN_FOOT_OFFSET_Y,
		}
	if ResourceLoader.exists(FRAMES_CHIMERA_DIR + "idle_0.png"):
		return {
			"dir": FRAMES_CHIMERA_DIR,
			"scale": CHIMERA_BASE_SCALE,
			"foot_offset_y": CHIMERA_FOOT_OFFSET_Y,
		}
	return {
		"dir": FRAMES_FALLBACK_DIR,
		"scale": HUMAN_BASE_SCALE,
		"foot_offset_y": HUMAN_FOOT_OFFSET_Y,
	}


## Membangun SpriteFrames dari folder frame animasi yang dipilih.
func _build_sprite_frames(frames_dir: String) -> SpriteFrames:
	var sf: SpriteFrames = SpriteFrames.new()
	sf.remove_animation("default")

	var anim_defs: Dictionary = {
		"idle": {"prefix": "idle", "fps": 5.5, "loop": true},
		"run": {"prefix": "run", "fps": 10.5, "loop": true},
		"attack": {"prefix": "attack", "fps": 12.0, "loop": false},
		"jump": {"prefix": "jump", "fps": 8.0, "loop": false},
	}
	if ResourceLoader.exists(frames_dir + "iaijutsu_0.png"):
		anim_defs["iaijutsu"] = {"prefix": "iaijutsu", "fps": 10.0, "loop": false}
	if ResourceLoader.exists(frames_dir + "parry_0.png"):
		anim_defs["parry"] = {"prefix": "parry", "fps": 12.0, "loop": false}
	for anim_name: String in anim_defs.keys():
		var cfg: Dictionary = anim_defs[anim_name]
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, float(cfg["fps"]))
		sf.set_animation_loop(anim_name, bool(cfg["loop"]))
		for i: int in range(4):
			var tex_path: String = "%s%s_%d.png" % [frames_dir, String(cfg["prefix"]), i]
			if ResourceLoader.exists(tex_path):
				var tex: Texture2D = load(tex_path) as Texture2D
				if tex != null:
					sf.add_frame(anim_name, tex)
	return sf


## Membangun AnimatedSprite2D frame-by-frame dari hasil lukisan tangan Edo (menggantikan rig tulang kaku).
func _setup_frame_animation() -> void:
	var cfg: Dictionary = _resolve_active_frames_config()
	var frames_dir: String = String(cfg["dir"])
	if not ResourceLoader.exists(frames_dir + "idle_0.png"):
		return
	_active_frames_dir = frames_dir
	_anim_base_scale = cfg["scale"] as Vector2
	_anim_foot_offset_y = float(cfg["foot_offset_y"])

	var anim: AnimatedSprite2D = AnimatedSprite2D.new()
	anim.name = "PlayerAnim"
	anim.sprite_frames = _build_sprite_frames(frames_dir)
	anim.scale = _anim_base_scale
	# Pastikan telapak kaki tepat menyentuh dasar hitbox player di y=+38
	anim.position = Vector2(0.0, 38.0 - _anim_foot_offset_y * _anim_base_scale.y)
	anim.play("idle")
	visual_root.add_child(anim)
	_anim_sprite = anim
	_use_frame_anim = true

	# Sembunyikan rig tulang lama karena animasi frame-by-frame sudah menyatu di lukisan
	if player_skeleton != null:
		player_skeleton.visible = false
	_ground_shadow = VfxSpawner.add_ground_shadow(self, 86.0, 38.0)


## Menukar set frame Chimera <-> Manusia Akhir bila progres 10/10 bagian tubuh berubah saat runtime.
func _refresh_frame_animation_form() -> void:
	if not _use_frame_anim or _anim_sprite == null:
		return
	var cfg: Dictionary = _resolve_active_frames_config()
	var target_dir: String = String(cfg["dir"])
	if target_dir == _active_frames_dir:
		return
	var prev_anim: StringName = _anim_sprite.animation
	var prev_playing: bool = _anim_sprite.is_playing()
	_active_frames_dir = target_dir
	_anim_base_scale = cfg["scale"] as Vector2
	_anim_foot_offset_y = float(cfg["foot_offset_y"])
	_anim_sprite.sprite_frames = _build_sprite_frames(target_dir)
	_anim_sprite.scale = _anim_base_scale
	_anim_sprite.position.y = 38.0 - _anim_foot_offset_y * _anim_base_scale.y
	if _anim_sprite.sprite_frames.has_animation(prev_anim):
		_anim_sprite.animation = prev_anim
		if prev_playing:
			_anim_sprite.play(prev_anim)


## Memperbarui efek kamera getar dan animasi setiap frame render.
func _process(delta: float) -> void:
	_anim_time += delta
	_update_camera_shake(delta)
	_update_visual_feedback()
	_update_cutout_animation(delta)


## Memproses input penyembuhan, dash-cancel, gerak, dan tempur tiap frame fisika.
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("switch_mode"):
		BodyPartManager.try_switch_mode()

	if Input.is_action_just_pressed("ofuda") and not combat.is_parrying and not movement.is_dashing:
		combat.try_use_right_arm_ability()

	if Input.is_action_just_pressed("heal") and not combat.is_attacking and not movement.is_dashing:
		resources.try_start_heal()

	if resources.is_healing:
		var move_x: float = Input.get_axis("move_left", "move_right")
		if move_x != 0.0 or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("dash") or Input.is_action_just_pressed("attack"):
			resources.interrupt_heal()

	# Dash membatalkan kombo maupun charge
	if Input.is_action_just_pressed("dash") and not combat.is_parrying:
		if combat.is_attacking or combat.is_charging_heavy:
			combat.cancel_combat()
		movement.try_dash()

	var input_locked: bool = resources.is_healing
	var slow_mult: float = 0.0 if combat.is_charging_heavy else (0.35 if combat.is_attacking and is_on_floor() else 1.0)

	var was_heavy_dashing: bool = combat.is_heavy_dashing()
	combat.process_combat(delta, input_locked or movement.is_dashing)
	if was_heavy_dashing or combat.is_heavy_dashing():
		move_and_slide()
	else:
		movement.process_movement(delta, input_locked, slow_mult)

	# Squash transisi halus ketika karakter berbalik arah hadap
	if movement.facing_dir != _last_facing_dir:
		_last_facing_dir = movement.facing_dir
		if absf(velocity.x) > 100.0 and is_on_floor():
			_squash_scale = Vector2(0.76, 1.12)
			VfxSpawner.spawn_dust_puff(self, global_position + Vector2(float(movement.facing_dir) * 8.0, 36.0), 4, 90.0)
		elif _squash_scale.x > 0.9:
			_squash_scale = Vector2(0.84, 1.08)

	visual_root.scale.x = float(movement.facing_dir)
	_emit_state_if_changed()


## Menambahkan squash tubuh yang mengikuti momen ancang-ancang dan snap serangan Samurai.
func _on_attack_phase_changed(phase: PlayerCombat.AttackPhase, label: String) -> void:
	# Squash tubuh yang mengikuti momen snap serangan berat/penutup
	if phase == PlayerCombat.AttackPhase.WINDUP:
		if label in ["COMBO_3", "HEAVY_ATTACK", "CAKAR_ONI"]:
			_squash_scale = Vector2(0.86, 1.16)
		else:
			_squash_scale = Vector2(0.92, 1.08)
	elif phase == PlayerCombat.AttackPhase.ACTIVE:
		if label in ["COMBO_3", "HEAVY_ATTACK", "CAKAR_ONI"]:
			_squash_scale = Vector2(1.26, 0.8)
			VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(movement.facing_dir) * 16.0, 38.0), 8, 175.0)
		elif label == "COMBO_2":
			_squash_scale = Vector2(1.18, 0.86)
			VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(movement.facing_dir) * 10.0, 38.0), 4, 105.0)
		else:
			_squash_scale = Vector2(1.14, 0.9)


## Memperbarui warna karakter untuk menandakan state aktif secara jelas.
func _update_visual_feedback() -> void:
	var target_color: Color = Color.WHITE
	if movement.is_dashing or (hurtbox != null and hurtbox.is_invincible and not health.is_hurt_invincible()):
		target_color = Color(0.45, 0.95, 1.0, 1.0)
	elif combat.is_parrying:
		target_color = Color(1.0, 0.88, 0.35, 1.0)
	elif resources.is_healing:
		target_color = Color(0.55, 0.95, 0.6, 1.0)
	elif combat.is_charging_heavy:
		var ratio: float = combat.get_heavy_charge_ratio()
		target_color = Color(1.0, 0.85 - ratio * 0.35, 0.4, 1.0)
	elif health.is_hurt_invincible():
		var flash_on: bool = int(Time.get_ticks_msec() / 80) % 2 == 0
		target_color = Color(1.0, 0.38, 0.38, 1.0) if flash_on else Color(0.95, 0.95, 0.95, 0.55)
	elif combat.is_attacking and combat.attack_phase == PlayerCombat.AttackPhase.ACTIVE:
		var atk_lbl: String = combat.get_combat_label()
		if atk_lbl == "COMBO_2":
			target_color = Color(1.08, 0.96, 0.78, 1.0)
		elif atk_lbl == "COMBO_3":
			target_color = Color(1.16, 0.78, 0.62, 1.0)
		elif atk_lbl in ["HEAVY_ATTACK", "CAKAR_ONI"]:
			target_color = Color(1.22, 0.68, 0.52, 1.0)
		else:
			target_color = Color(1.04, 0.99, 0.93, 1.0)
	else:
		target_color = Color(1.03, 0.97, 0.91, 1.0) if (_use_frame_anim or player_skeleton != null) else Color(0.92, 0.9, 0.85, 1.0)

	if _anim_sprite != null:
		_anim_sprite.modulate = target_color
	elif player_skeleton != null:
		player_skeleton.modulate = target_color
	elif body_rect != null:
		body_rect.color = target_color


## Mengevaluasi pose 3-tahap (WINDUP -> SNAP/ACTIVE -> FOLLOW-THROUGH) agar gerakan Samurai hidup dan berat.
func _evaluate_attack_pose(label: String, phase: PlayerCombat.AttackPhase, t: float) -> Dictionary:
	var snap_ease: float = 1.0 - pow(1.0 - t, 3.0)
	var wind_ease: float = t * t
	var rec_ease: float = 1.0 - pow(1.0 - t, 2.0)

	# Pose default [hip_y, torso, head, arm_r, arm_l, leg_f, leg_b, katana]
	var wind: Dictionary = {"hip": 52.0, "torso": -0.26, "head": 0.14, "ar": -1.35, "al": 0.45, "lf": -0.25, "lb": 0.35, "kat": -0.65}
	var strike: Dictionary = {"hip": 48.0, "torso": 0.34, "head": -0.14, "ar": 1.05, "al": -0.78, "lf": -0.45, "lb": 0.55, "kat": 0.82}
	var follow: Dictionary = {"hip": 54.0, "torso": 0.42, "head": -0.18, "ar": 1.28, "al": -0.92, "lf": -0.5, "lb": 0.62, "kat": 1.04}
	var guard: Dictionary = {"hip": 40.0, "torso": 0.04, "head": -0.02, "ar": 0.15, "al": -0.15, "lf": 0.0, "lb": 0.0, "kat": 0.0}

	match label:
		"COMBO_2":
			wind = {"hip": 62.0, "torso": 0.24, "head": -0.1, "ar": 1.22, "al": -0.4, "lf": -0.35, "lb": 0.48, "kat": 0.95}
			strike = {"hip": 36.0, "torso": -0.22, "head": 0.08, "ar": -1.18, "al": 0.62, "lf": -0.18, "lb": 0.3, "kat": -0.75}
			follow = {"hip": 32.0, "torso": -0.28, "head": 0.12, "ar": -1.42, "al": 0.72, "lf": -0.14, "lb": 0.28, "kat": -0.95}
		"COMBO_3":
			wind = {"hip": 28.0, "torso": -0.38, "head": 0.2, "ar": -2.05, "al": -0.95, "lf": -0.28, "lb": 0.25, "kat": -0.85}
			strike = {"hip": 60.0, "torso": 0.46, "head": -0.2, "ar": 1.25, "al": -0.88, "lf": -0.55, "lb": 0.68, "kat": 0.98}
			follow = {"hip": 66.0, "torso": 0.52, "head": -0.22, "ar": 1.38, "al": -1.0, "lf": -0.58, "lb": 0.72, "kat": 1.12}
		"HEAVY_ATTACK":
			wind = {"hip": 70.0, "torso": 0.22, "head": -0.08, "ar": -1.68, "al": 0.52, "lf": -0.48, "lb": 0.62, "kat": -0.98}
			strike = {"hip": 48.0, "torso": 0.48, "head": -0.22, "ar": 1.32, "al": -1.02, "lf": -0.62, "lb": 0.78, "kat": 1.05}
			follow = {"hip": 52.0, "torso": 0.42, "head": -0.16, "ar": 1.48, "al": -0.95, "lf": -0.58, "lb": 0.74, "kat": 1.22}
		"CAKAR_ONI":
			wind = {"hip": 58.0, "torso": -0.34, "head": 0.16, "ar": -1.85, "al": 0.65, "lf": -0.38, "lb": 0.48, "kat": -0.5}
			strike = {"hip": 44.0, "torso": 0.48, "head": -0.18, "ar": 1.28, "al": -0.96, "lf": -0.52, "lb": 0.65, "kat": 0.85}
			follow = {"hip": 52.0, "torso": 0.36, "head": -0.12, "ar": 1.4, "al": -0.82, "lf": -0.44, "lb": 0.55, "kat": 0.92}
		"POGO":
			wind = {"hip": 30.0, "torso": -0.12, "head": 0.08, "ar": -0.9, "al": -0.5, "lf": -0.45, "lb": -0.35, "kat": 0.25}
			strike = {"hip": 44.0, "torso": 0.26, "head": -0.12, "ar": 1.48, "al": -0.65, "lf": -0.52, "lb": -0.28, "kat": 1.05}
			follow = {"hip": 40.0, "torso": 0.18, "head": -0.06, "ar": 1.32, "al": -0.55, "lf": -0.38, "lb": -0.25, "kat": 0.9}

	if phase == PlayerCombat.AttackPhase.WINDUP:
		return _lerp_pose(guard, wind, wind_ease)
	elif phase == PlayerCombat.AttackPhase.ACTIVE:
		return _lerp_pose(wind, strike, snap_ease)
	else:
		# Pertama sedikit overshoot ke follow-through, lalu kembali halus ke kuda-kuda
		if t < 0.35:
			return _lerp_pose(strike, follow, t / 0.35)
		return _lerp_pose(follow, guard, (rec_ease - 0.35) / 0.65)


## Melakukan interpolasi antar dua kamus pose tulang Player.
func _lerp_pose(a: Dictionary, b: Dictionary, weight: float) -> Dictionary:
	var w: float = clampf(weight, 0.0, 1.0)
	return {
		"hip": lerpf(float(a["hip"]), float(b["hip"]), w),
		"torso": lerpf(float(a["torso"]), float(b["torso"]), w),
		"head": lerpf(float(a["head"]), float(b["head"]), w),
		"ar": lerpf(float(a["ar"]), float(b["ar"]), w),
		"al": lerpf(float(a["al"]), float(b["al"]), w),
		"lf": lerpf(float(a["lf"]), float(b["lf"]), w),
		"lb": lerpf(float(a["lb"]), float(b["lb"]), w),
		"kat": lerpf(float(a["kat"]), float(b["kat"]), w),
	}


## Menganimasikan AnimatedSprite2D frame-by-frame (atau rig Skeleton2D bila frame tidak tersedia).
func _update_cutout_animation(delta: float) -> void:
	if _use_frame_anim and _anim_sprite != null:
		_update_frame_animation(delta)
		return
	if player_skeleton == null or bone_hip == null:
		return

	var hip_y: float = 40.0
	var torso_rot: float = 0.0
	var head_rot: float = 0.0
	var arm_r_rot: float = 0.15
	var arm_l_rot: float = -0.15
	var leg_f_rot: float = 0.0
	var leg_b_rot: float = 0.0
	var katana_rot: float = 0.0
	var blend: float = clampf(delta * 16.0, 0.0, 1.0)

	if combat.is_attacking and combat.attack_phase != PlayerCombat.AttackPhase.NONE:
		var pose: Dictionary = _evaluate_attack_pose(combat.get_combat_label(), combat.attack_phase, combat.get_phase_progress())
		hip_y = float(pose["hip"])
		torso_rot = float(pose["torso"])
		head_rot = float(pose["head"])
		arm_r_rot = float(pose["ar"])
		arm_l_rot = float(pose["al"])
		leg_f_rot = float(pose["lf"])
		leg_b_rot = float(pose["lb"])
		katana_rot = float(pose["kat"])
		blend = clampf(delta * (34.0 if combat.attack_phase == PlayerCombat.AttackPhase.ACTIVE else 22.0), 0.0, 1.0)
	elif movement.is_dashing:
		torso_rot = 0.44
		head_rot = -0.22
		hip_y = 48.0
		arm_r_rot = -0.78
		arm_l_rot = -0.95
		leg_f_rot = 0.56
		leg_b_rot = -0.68
		katana_rot = -0.45
		blend = clampf(delta * 26.0, 0.0, 1.0)
	elif combat.is_parrying:
		hip_y = 46.0
		torso_rot = -0.12
		head_rot = 0.05
		arm_r_rot = -1.05
		katana_rot = -0.82
		arm_l_rot = -0.35
		leg_f_rot = -0.24
		leg_b_rot = 0.28
		blend = clampf(delta * 28.0, 0.0, 1.0)
	elif combat.is_charging_heavy:
		var ch: float = combat.get_heavy_charge_ratio()
		var tremor: float = sin(_anim_time * 42.0) * 0.03 * ch
		hip_y = 46.0 + ch * 24.0
		torso_rot = -0.12 - ch * 0.14 + tremor
		head_rot = 0.08 + ch * 0.08
		arm_r_rot = -1.2 - ch * 0.48 + tremor
		katana_rot = -0.6 - ch * 0.35
		arm_l_rot = 0.25 + ch * 0.3
		leg_f_rot = -0.25 - ch * 0.22
		leg_b_rot = 0.32 + ch * 0.28
		blend = clampf(delta * 18.0, 0.0, 1.0)
	elif not is_on_floor():
		if velocity.y < 0.0:
			var rise_t: float = clampf(-velocity.y / 620.0, 0.0, 1.0)
			hip_y = 32.0
			torso_rot = -0.06 - rise_t * 0.08
			head_rot = 0.06
			leg_f_rot = -0.52 * rise_t - 0.18
			leg_b_rot = 0.42 * rise_t
			arm_r_rot = -0.42
			arm_l_rot = -0.56
			katana_rot = -0.25
		else:
			var fall_t: float = clampf(velocity.y / 700.0, 0.0, 1.0)
			hip_y = 36.0
			torso_rot = 0.14 + fall_t * 0.08
			head_rot = -0.08
			leg_f_rot = 0.28 * fall_t
			leg_b_rot = -0.34 * fall_t
			arm_r_rot = -0.68
			arm_l_rot = -0.78
			katana_rot = -0.42
	elif absf(velocity.x) > 25.0:
		# Siklus langkah 4-fase (contact -> down -> passing -> high)
		var speed_ratio: float = clampf(absf(velocity.x) / maxf(1.0, config.move_speed), 0.35, 1.15)
		var cycle: float = _anim_time * (11.5 * speed_ratio + 2.5)
		var stride: float = sin(cycle)
		var bounce: float = cos(cycle * 2.0)
		hip_y = 42.0 - bounce * 9.5 * speed_ratio
		torso_rot = (0.18 * speed_ratio) + sin(cycle * 2.0) * 0.045
		head_rot = -0.09 - sin(cycle * 2.0) * 0.035
		leg_f_rot = stride * 0.68 * speed_ratio
		leg_b_rot = -stride * 0.68 * speed_ratio
		arm_r_rot = 0.22 - stride * 0.42 * speed_ratio
		arm_l_rot = -0.22 + stride * 0.48 * speed_ratio
		katana_rot = -0.26 + cos(cycle) * 0.08
	else:
		# Napas ksatria halus dan bergoyang lembut ditiup angin
		var breath: float = sin(_anim_time * 2.4)
		var sway: float = cos(_anim_time * 1.3)
		hip_y = 40.0 + breath * 5.0
		torso_rot = breath * 0.032 + sway * 0.015
		head_rot = -breath * 0.038 + sway * 0.02
		arm_r_rot = 0.14 + breath * 0.05
		arm_l_rot = -0.14 - breath * 0.05
		katana_rot = -0.06 + breath * 0.03

	bone_hip.position.y = lerpf(bone_hip.position.y, hip_y, blend)
	if bone_torso != null:
		bone_torso.rotation = lerpf(bone_torso.rotation, torso_rot, blend)
	if bone_head != null:
		bone_head.rotation = lerpf(bone_head.rotation, head_rot, blend)
	if bone_arm_right != null:
		bone_arm_right.rotation = lerpf(bone_arm_right.rotation, arm_r_rot, blend)
	if bone_arm_left != null:
		bone_arm_left.rotation = lerpf(bone_arm_left.rotation, arm_l_rot, blend)
	if bone_leg_front != null:
		bone_leg_front.rotation = lerpf(bone_leg_front.rotation, leg_f_rot, blend)
	if bone_leg_back != null:
		bone_leg_back.rotation = lerpf(bone_leg_back.rotation, leg_b_rot, blend)
	if bone_katana != null:
		bone_katana.rotation = lerpf(bone_katana.rotation, katana_rot, blend)

	# Squash & stretch responsif saat lompat, mendarat (menyesuaikan kecepatan jatuh), dan debu langkah
	var on_floor_now: bool = is_on_floor()
	if not on_floor_now:
		_last_air_vel_y = velocity.y
	if _was_on_floor_visual and not on_floor_now and velocity.y < -100.0:
		_squash_scale = Vector2(0.76, 1.28)
		VfxSpawner.spawn_dust_puff(self, global_position + Vector2(0.0, 36.0), 7, 125.0)
	elif not _was_on_floor_visual and on_floor_now:
		var impact: float = clampf(_last_air_vel_y / 780.0, 0.35, 1.0)
		_squash_scale = Vector2(1.0 + 0.32 * impact, 1.0 - 0.28 * impact)
		bone_hip.position.y += 14.0 * impact
		VfxSpawner.spawn_dust_puff(self, global_position + Vector2(0.0, 36.0), 6 + roundi(impact * 5.0), 140.0 + impact * 60.0)
		_last_air_vel_y = 0.0
	_was_on_floor_visual = on_floor_now

	if movement.is_dashing:
		_dash_ghost_timer -= delta
		if _dash_ghost_timer <= 0.0:
			_dash_ghost_timer = 0.042
			VfxSpawner.spawn_afterimage(self, global_position + Vector2(0.0, -4.0), Vector2(float(movement.facing_dir) * 0.14, 0.14), TEX_SLASH_GHOST, Color(0.45, 0.9, 1.0, 0.5))
	elif on_floor_now and absf(velocity.x) > 120.0:
		_run_dust_timer -= delta
		if _run_dust_timer <= 0.0:
			_run_dust_timer = 0.22
			VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(movement.facing_dir) * 10.0, 36.0), 3, 75.0)
	else:
		_run_dust_timer = 0.0

	_squash_scale = _squash_scale.lerp(Vector2.ONE, clampf(delta * 13.0, 0.0, 1.0))
	player_skeleton.scale = Vector2(BASE_RIG_SCALE.x * _squash_scale.x, BASE_RIG_SCALE.y * _squash_scale.y)


## Menjalankan animasi sprite frame-by-frame Player (sinkron dengan fase tempur, lompat, lari, dan squash-stretch).
func _update_frame_animation(delta: float) -> void:
	var on_floor_now: bool = is_on_floor()
	if not on_floor_now:
		_last_air_vel_y = velocity.y
	if _was_on_floor_visual and not on_floor_now and velocity.y < -100.0:
		_squash_scale = Vector2(0.84, 1.18)
		VfxSpawner.spawn_dust_puff(self, global_position + Vector2(0.0, 36.0), 7, 125.0)
	elif not _was_on_floor_visual and on_floor_now:
		var impact: float = clampf(_last_air_vel_y / 780.0, 0.35, 1.0)
		_squash_scale = Vector2(1.0 + 0.22 * impact, 1.0 - 0.18 * impact)
		VfxSpawner.spawn_dust_puff(self, global_position + Vector2(0.0, 36.0), 6 + roundi(impact * 5.0), 140.0 + impact * 55.0)
		_last_air_vel_y = 0.0
	_was_on_floor_visual = on_floor_now

	if movement.is_dashing:
		_dash_ghost_timer -= delta
		if _dash_ghost_timer <= 0.0:
			_dash_ghost_timer = 0.042
			var ghost_tex: Texture2D = _anim_sprite.sprite_frames.get_frame_texture(_anim_sprite.animation, _anim_sprite.frame)
			VfxSpawner.spawn_afterimage(self, _anim_sprite.global_position, Vector2(float(movement.facing_dir) * _anim_base_scale.x, _anim_base_scale.y), ghost_tex, Color(0.45, 0.9, 1.0, 0.45))
	elif on_floor_now and absf(velocity.x) > 120.0:
		_run_dust_timer -= delta
		if _run_dust_timer <= 0.0:
			_run_dust_timer = 0.24
			VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(movement.facing_dir) * 12.0, 36.0), 3, 75.0)
	else:
		_run_dust_timer = 0.0

	if combat.is_attacking and combat.attack_phase != PlayerCombat.AttackPhase.NONE:
		var use_iaijutsu: bool = combat.get_combat_label() == "HEAVY_ATTACK" and _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation(&"iaijutsu")
		if use_iaijutsu:
			if _anim_sprite.animation != &"iaijutsu":
				_anim_sprite.animation = &"iaijutsu"
			_anim_sprite.pause()
			match combat.attack_phase:
				PlayerCombat.AttackPhase.WINDUP:
					_anim_sprite.frame = 1
				PlayerCombat.AttackPhase.ACTIVE:
					_anim_sprite.frame = 2
				PlayerCombat.AttackPhase.RECOVER:
					_anim_sprite.frame = 3
		else:
			if _anim_sprite.animation != &"attack":
				_anim_sprite.animation = &"attack"
			_anim_sprite.pause()
			var t: float = combat.get_phase_progress()
			match combat.attack_phase:
				PlayerCombat.AttackPhase.WINDUP:
					_anim_sprite.frame = 0
				PlayerCombat.AttackPhase.ACTIVE:
					_anim_sprite.frame = 1
				PlayerCombat.AttackPhase.RECOVER:
					_anim_sprite.frame = 2 if t < 0.55 else 3
	elif combat.is_parry_clashing():
		if _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation(&"parry"):
			if _anim_sprite.animation != &"parry":
				_anim_sprite.animation = &"parry"
			_anim_sprite.pause()
			var pt: float = combat.get_parry_clash_progress()
			if pt < 0.62:
				_anim_sprite.frame = 2 if combat.is_parry_clash_heavy() else 1
			else:
				_anim_sprite.frame = 3
		else:
			_anim_sprite.animation = &"attack"
			_anim_sprite.pause()
			_anim_sprite.frame = 0
		_squash_scale = _squash_scale.lerp(Vector2(1.16 if combat.is_parry_clash_heavy() else 1.08, 0.86 if combat.is_parry_clash_heavy() else 0.92), clampf(delta * 26.0, 0.0, 1.0))
	elif combat.is_parrying:
		if _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation(&"parry"):
			if _anim_sprite.animation != &"parry":
				_anim_sprite.animation = &"parry"
			_anim_sprite.pause()
			_anim_sprite.frame = 0
		else:
			_anim_sprite.animation = &"attack"
			_anim_sprite.pause()
			_anim_sprite.frame = 0
		_squash_scale = _squash_scale.lerp(Vector2(0.92, 1.06), clampf(delta * 20.0, 0.0, 1.0))
	elif combat.is_charging_heavy:
		var ratio: float = combat.get_heavy_charge_ratio()
		if _anim_sprite.sprite_frames != null and _anim_sprite.sprite_frames.has_animation(&"iaijutsu"):
			if _anim_sprite.animation != &"iaijutsu":
				_anim_sprite.animation = &"iaijutsu"
			_anim_sprite.pause()
			_anim_sprite.frame = 1 if ratio >= 1.0 else 0
		else:
			_anim_sprite.animation = &"attack"
			_anim_sprite.pause()
			_anim_sprite.frame = 0
	elif movement.is_dashing:
		_anim_sprite.animation = &"run"
		_anim_sprite.pause()
		_anim_sprite.frame = 3
	elif not on_floor_now:
		_anim_sprite.animation = &"jump"
		_anim_sprite.pause()
		if velocity.y < -140.0:
			_anim_sprite.frame = 0
		elif velocity.y < 80.0:
			_anim_sprite.frame = 1
		else:
			_anim_sprite.frame = 2
	elif absf(velocity.x) > 25.0:
		if _anim_sprite.animation != &"run" or not _anim_sprite.is_playing():
			_anim_sprite.play(&"run")
	else:
		if _anim_sprite.animation != &"idle" or not _anim_sprite.is_playing():
			_anim_sprite.play(&"idle")

	_squash_scale = _squash_scale.lerp(Vector2.ONE, clampf(delta * 14.0, 0.0, 1.0))
	_anim_sprite.scale = Vector2(_anim_base_scale.x * _squash_scale.x, _anim_base_scale.y * _squash_scale.y)
	_anim_sprite.position.y = 38.0 - _anim_foot_offset_y * _anim_sprite.scale.y
	if _ground_shadow != null:
		_ground_shadow.visible = on_floor_now or velocity.y > 0.0
		_ground_shadow.scale.x = (86.0 / 128.0) * (1.0 if on_floor_now else 0.7)


## Memicu efek squash horizontal dan debu saat mulai melakukan dash.
func _on_dash_started() -> void:
	_squash_scale = Vector2(1.36, 0.72)
	_dash_ghost_timer = 0.01
	VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(movement.facing_dir) * 12.0, 34.0), 8, 170.0)


## Memperbarui sprite bagian tubuh saat bagian pulih, mode berganti, atau pin Kuil berubah.
func _on_body_part_or_mode_changed(_arg: Variant = null, _arg2: Variant = null) -> void:
	_refresh_frame_animation_form()
	_refresh_body_part_sprites()
	_refresh_yokai_curse_overlay()


## Menukar tekstur lengan kanan sesuai mode efektif (memperhatikan pin Kuil di P3).
func _refresh_body_part_sprites() -> void:
	if arm_right_sprite == null:
		return
	var right_restored: bool = &"right_arm" in GameState.restored_body_parts
	var eff_mode: StringName = BodyPartManager.get_effective_mode(&"right_arm")
	if right_restored and eff_mode == &"hero":
		arm_right_sprite.texture = TEX_ARM_HUMAN
	else:
		arm_right_sprite.texture = TEX_ARM_YOKAI


## Mengirim perubahan state ke EventBus hanya ketika berubah.
func _emit_state_if_changed() -> void:
	var state_text: String = _compose_state_name()
	if state_text != _last_reported_state:
		_last_reported_state = state_text
		EventBus.player_state_changed.emit(state_text)


## Menggabungkan state gerak, tempur, dan healing ke satu teks ringkas.
func _compose_state_name() -> String:
	if resources.is_healing:
		return "HEAL_HYOTAN"
	var combat_label: String = combat.get_combat_label()
	if not combat_label.is_empty():
		return "%s (%s)" % [movement.get_state_label(), combat_label]
	return movement.get_state_label()


## Memutus serangan saat terluka dan menerapkan knockback menjauhi sumber serangan.
func _on_health_damaged(damage_info: DamageInfo) -> void:
	combat.cancel_combat()
	var dir_away: float = -float(movement.facing_dir)
	if damage_info.source is Node2D:
		var diff_x: float = global_position.x - (damage_info.source as Node2D).global_position.x
		if absf(diff_x) > 1.0:
			dir_away = 1.0 if diff_x > 0.0 else -1.0
	var kb: Vector2 = damage_info.knockback
	if kb == Vector2.ZERO:
		kb = Vector2(dir_away * config.hurt_knockback.x, config.hurt_knockback.y)
	movement.apply_knockback(kb)


## Mengembalikan Player ke posisi awal dan memulihkan HP saat mati.
func _on_health_died() -> void:
	combat.cancel_combat()
	global_position = _spawn_position
	velocity = Vector2.ZERO
	health.reset_health()
	resources.refill_hyotan()
	EventBus.player_died.emit()


## Memperbarui titik respawn di Kuil sekaligus memulihkan HP dan seluruh isi Hyotan.
func restore_at_checkpoint(checkpoint_pos: Vector2) -> void:
	_spawn_position = checkpoint_pos
	health.reset_health()
	resources.refill_hyotan()


## Menghentikan waktu singkat (hit-stop) agar pukulan terasa berbobot.
func _on_hit_stop_requested(duration_sec: float) -> void:
	if _hit_stop_active or duration_sec <= 0.0:
		return
	_hit_stop_active = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration_sec, true, false, true).timeout
	Engine.time_scale = 1.0
	_hit_stop_active = false


## Mengaktifkan getar kamera singkat yang mereda halus (cap lembut untuk guncangan besar).
func _on_camera_shake_requested(intensity: float, duration_sec: float) -> void:
	var toned: float = intensity if intensity <= 4.5 else minf(intensity * 0.52, 6.2)
	_shake_intensity = maxf(_shake_intensity, toned)
	_shake_timer = maxf(_shake_timer, duration_sec)
	_shake_duration_total = maxf(_shake_duration_total, maxf(0.05, duration_sec))


## Menggeser offset kamera dengan fade-out kuadratis agar getaran mereda mulus ke nol.
func _update_camera_shake(delta: float) -> void:
	if camera == null:
		return
	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
		var t: float = clampf(_shake_timer / maxf(0.05, _shake_duration_total), 0.0, 1.0)
		var cur_amp: float = _shake_intensity * (t * t)
		camera.offset = Vector2(
			randf_range(-cur_amp, cur_amp),
			randf_range(-cur_amp, cur_amp)
		)
		if _shake_timer <= 0.0:
			_shake_intensity = 0.0
			_shake_duration_total = 0.1
			camera.offset = Vector2.ZERO
