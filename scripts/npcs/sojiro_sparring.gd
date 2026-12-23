class_name SojiroSparring
extends CharacterBody2D
## Mentor Sōjirō: mode NPC damai & mode Latih Tanding (telegraf aura emas/merah, sapuan tinta tongkat, tanpa kotak polos).

signal parry_practiced
signal dodge_practiced
signal sparring_completed
signal attack_telegraphed(is_gold: bool)

enum MentorState {
	PEACEFUL,
	IDLE_GUARD,
	APPROACH,
	TELEGRAPH,
	ATTACK,
	STAGGER,
	DONE,
}

const TEX_INK_SLASH: Texture2D = preload("res://assets/art/fx/ink_slash.png")
const SOJIRO_ID: StringName = &"mentor_sojiro_sparring"

@export var max_hp: int = 200
@export var stop_hp_threshold: int = 20
@export var approach_speed: float = 210.0
@export var attack_range: float = 122.0
@export var telegraph_duration: float = 0.72
@export var attack_duration: float = 0.22
@export var attack_cooldown: float = 1.25
@export var gold_attack_damage: int = 8
@export var red_attack_damage: int = 12
@export var arena_min_x: float = 680.0
@export var arena_max_x: float = 1780.0
@export var gravity: float = 1550.0

var current_hp: int = 200
var sparring_active: bool = false

var _state: MentorState = MentorState.PEACEFUL
var _state_timer: float = 0.0
var _cooldown_timer: float = 0.8
var _facing_dir: int = -1 # Asli PNG menghadap kiri (-1)
var _next_is_gold: bool = true
var _anim_time: float = 0.0
var _squash: Vector2 = Vector2.ONE
var _player_ref: Player = null
var _home_pos: Vector2 = Vector2.ZERO
var _player_dashed_during_red: bool = false

@onready var visual_root: Node2D = $Visual
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var attack_hitbox: HitboxComponent = $Visual/AttackHitbox
@onready var anim_sprite: AnimatedSprite2D = null
var _telegraph_halo: Sprite2D = null
var _has_attack_anim: bool = false
var _has_walk_anim: bool = false
var _step_dust_timer: float = 0.0
var _glint_playing: bool = false
var _glint_done_once: bool = false
var _is_talking: bool = false
var _player_nearby: bool = false
var _stroll_min_x: float = 850.0
var _stroll_max_x: float = 1070.0
var _stroll_dir: int = 1
var _stroll_pause_timer: float = 1.6
var _stroll_speed: float = 58.0


## Menyiapkan animasi Sōjirō, aura telegraf radial emas/merah, dan sinyal tempur.
func _ready() -> void:
	_home_pos = global_position
	current_hp = max_hp
	_player_ref = get_tree().get_first_node_in_group("player") as Player
	_setup_animations()
	_setup_telegraph_halo()

	if hurtbox != null:
		hurtbox.is_invincible = true
		hurtbox.damage_received.connect(_on_damage_received)
	if attack_hitbox != null:
		attack_hitbox.hit_parried.connect(_on_attack_parried)
		attack_hitbox.deactivate()
	_apply_facing()


## Memuat animasi idle 4-frame (dan otomatis memuat attack 4-frame bila Prompt 7 sudah tersedia).
func _setup_animations() -> void:
	var dir: String = "res://assets/art/npcs/sojiro/"
	if not ResourceLoader.exists(dir + "idle_0.png"):
		return
	var sf: SpriteFrames = SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("idle")
	sf.set_animation_speed("idle", 3.4)
	sf.set_animation_loop("idle", true)
	for i: int in range(4):
		var p: String = "%sidle_%d.png" % [dir, i]
		if ResourceLoader.exists(p):
			sf.add_frame("idle", load(p) as Texture2D)

	if ResourceLoader.exists(dir + "attack_0.png"):
		_has_attack_anim = true
		sf.add_animation("attack")
		sf.set_animation_speed("attack", 10.0)
		sf.set_animation_loop("attack", false)
		for i: int in range(4):
			var ap: String = "%sattack_%d.png" % [dir, i]
			if ResourceLoader.exists(ap):
				sf.add_frame("attack", load(ap) as Texture2D)

	if ResourceLoader.exists(dir + "walk_0.png"):
		_has_walk_anim = true
		sf.add_animation("walk")
		sf.set_animation_speed("walk", 6.2)
		sf.set_animation_loop("walk", true)
		for i: int in range(4):
			var wp: String = "%swalk_%d.png" % [dir, i]
			if ResourceLoader.exists(wp):
				sf.add_frame("walk", load(wp) as Texture2D)

	var anim: AnimatedSprite2D = AnimatedSprite2D.new()
	anim.name = "SojiroAnim"
	anim.sprite_frames = sf
	anim.scale = Vector2(0.32, 0.32)
	# Kaki sandal PNG 440x520 berada di y=496 (pusat=260, offset=+236); dasar hitbox di y=0
	anim.position = Vector2(0.0, -236.0 * 0.32)
	anim.play("idle")
	visual_root.add_child(anim)
	anim_sprite = anim
	var ph: Node2D = visual_root.get_node_or_null("Placeholder") as Node2D
	if ph != null:
		ph.visible = false
	VfxSpawner.add_ground_shadow(self, 84.0, 0.0)


## Membuat aura kilau radial lembut di ujung tongkat untuk telegraf serangan emas/merah (bukan kotak polos).
func _setup_telegraph_halo() -> void:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.96, 0.82, 0.96))
	grad.add_point(0.45, Color(1.0, 0.82, 0.3, 0.5))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 0.72, 0.15, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 160
	tex.height = 160
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.gradient = grad

	var halo: Sprite2D = Sprite2D.new()
	halo.name = "StaffTelegraphHalo"
	halo.texture = tex
	halo.position = Vector2(-42.0, -82.0)
	halo.visible = false
	halo.z_index = 6
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = mat
	visual_root.add_child(halo)
	_telegraph_halo = halo


## Memunculkan kilatan singkat mata kuning amber halus sekali saja sebagai foreshadowing Sōjirō.
func play_amber_eye_glint() -> void:
	if visual_root == null or _glint_playing or _glint_done_once:
		return
	_glint_playing = true
	_glint_done_once = true
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.94, 0.56, 0.95))
	grad.add_point(0.4, Color(1.0, 0.72, 0.14, 0.62))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 0.54, 0.08, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 48
	tex.height = 48
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.gradient = grad

	var glint: Sprite2D = Sprite2D.new()
	glint.name = "AmberEyeGlintFX"
	glint.texture = tex
	# Posisi tepat di bawah tepi caping menghadap kiri (-1) di dalam visual_root
	glint.position = Vector2(-12.0, -118.0)
	glint.scale = Vector2(0.18, 0.08)
	glint.z_index = 8
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glint.material = mat
	visual_root.add_child(glint)

	var tw: Tween = create_tween()
	tw.tween_property(glint, "scale", Vector2(1.1, 0.34), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.22)
	tw.tween_property(glint, "scale", Vector2(0.05, 0.02), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(glint, "modulate:a", 0.0, 0.24)
	tw.tween_callback(func() -> void:
		if is_instance_valid(glint):
			glint.queue_free()
		_glint_playing = false
	)


## Mengatur apakah pemain sedang berdiri dekat agar Sōjirō berhenti jalan santai & menghadap pemain.
func set_player_nearby(nearby: bool) -> void:
	_player_nearby = nearby
	if nearby and not sparring_active:
		velocity.x = 0.0
		_face_player()
		if anim_sprite != null and not _is_talking and (anim_sprite.animation != &"idle" or not anim_sprite.is_playing()):
			anim_sprite.speed_scale = 1.0
			anim_sprite.play(&"idle")


## Memulai sesi Latih Tanding aman melawan Sōjirō.
func start_sparring() -> void:
	if sparring_active:
		return
	sparring_active = true
	current_hp = max_hp
	_next_is_gold = true
	_cooldown_timer = 0.75
	_state = MentorState.IDLE_GUARD
	if hurtbox != null:
		hurtbox.is_invincible = false
	EventBus.boss_encounter_started.emit(SOJIRO_ID)
	EventBus.boss_health_changed.emit(SOJIRO_ID, current_hp, max_hp)
	EventBus.boss_phase_changed.emit(SOJIRO_ID, 1)


## Menghentikan latih tanding dan mengembalikan Sōjirō ke sikap mentor tenang.
func stop_sparring() -> void:
	sparring_active = false
	_state = MentorState.DONE
	velocity = Vector2.ZERO
	if hurtbox != null:
		hurtbox.is_invincible = true
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if _telegraph_halo != null:
		_telegraph_halo.visible = false
	if anim_sprite != null:
		anim_sprite.modulate = Color.WHITE
		anim_sprite.play(&"idle")
	EventBus.boss_encounter_finished.emit(SOJIRO_ID)


## Mengatur gestur berbicara saat dialog terbuka di luar latih tanding.
func set_talking(talking: bool) -> void:
	_is_talking = talking
	if sparring_active or anim_sprite == null:
		return
	anim_sprite.speed_scale = 1.0
	if talking:
		velocity.x = 0.0
		_face_player()
		anim_sprite.animation = &"idle"
		anim_sprite.pause()
		anim_sprite.frame = 2
	elif anim_sprite.animation != &"idle" or not anim_sprite.is_playing():
		anim_sprite.play(&"idle")


## Memproses fisika dan AI latih tanding Sōjirō tiap frame fisika.
func _physics_process(delta: float) -> void:
	_anim_time += delta
	if not is_on_floor():
		velocity.y += gravity * delta
	if _player_ref == null:
		_player_ref = get_tree().get_first_node_in_group("player") as Player

	if sparring_active:
		match _state:
			MentorState.IDLE_GUARD:
				velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
				_face_player()
				if anim_sprite != null and anim_sprite.animation != &"attack" and (anim_sprite.animation != &"idle" or not anim_sprite.is_playing()):
					anim_sprite.play(&"idle")
				_cooldown_timer -= delta
				if _cooldown_timer <= 0.0:
					_state = MentorState.APPROACH
			MentorState.APPROACH:
				_process_approach()
				if _has_walk_anim and anim_sprite != null and absf(velocity.x) > 25.0:
					if anim_sprite.animation != &"walk" or not anim_sprite.is_playing():
						anim_sprite.play(&"walk")
				if absf(velocity.x) > 40.0 and is_on_floor():
					_step_dust_timer -= delta
					if _step_dust_timer <= 0.0:
						_step_dust_timer = 0.28
						VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(_facing_dir) * 8.0, 0.0), 3, 65.0)
			MentorState.TELEGRAPH:
				velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
				if not _next_is_gold and _player_ref != null and _player_ref.movement != null and _player_ref.movement.is_dashing:
					_player_dashed_during_red = true
				_update_telegraph_visual()
				_state_timer -= delta
				if _state_timer <= 0.0:
					_enter_attack()
			MentorState.ATTACK:
				velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
				if not _next_is_gold and _player_ref != null and _player_ref.movement != null and _player_ref.movement.is_dashing:
					_player_dashed_during_red = true
				if _has_attack_anim and anim_sprite != null:
					var prog: float = 1.0 - clampf(_state_timer / maxf(0.05, attack_duration), 0.0, 1.0)
					anim_sprite.frame = 1 if prog < 0.55 else 2
				_state_timer -= delta
				if _state_timer <= 0.0:
					_exit_attack()
			MentorState.STAGGER:
				velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
				_state_timer -= delta
				if _state_timer <= 0.0:
					_state = MentorState.IDLE_GUARD
					_cooldown_timer = 0.7
					if anim_sprite != null:
						anim_sprite.modulate = Color.WHITE
	else:
		_process_peaceful_stroll(delta)

	move_and_slide()
	if sparring_active:
		global_position.x = clampf(global_position.x, arena_min_x, arena_max_x)
	_update_visual_squash(delta)


## Membuat Sōjirō jalan santai bolak-balik di halaman saat tidak sedang bicara, didekati, atau sparring.
func _process_peaceful_stroll(delta: float) -> void:
	if _is_talking or _player_nearby:
		velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
		if _player_nearby:
			_face_player()
		if anim_sprite != null and not _is_talking and (anim_sprite.animation != &"idle" or not anim_sprite.is_playing()):
			anim_sprite.speed_scale = 1.0
			anim_sprite.play(&"idle")
		return

	if _stroll_pause_timer > 0.0:
		_stroll_pause_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
		if anim_sprite != null and (anim_sprite.animation != &"idle" or not anim_sprite.is_playing()):
			anim_sprite.speed_scale = 1.0
			anim_sprite.play(&"idle")
		return

	_facing_dir = _stroll_dir
	_apply_facing()
	velocity.x = float(_stroll_dir) * _stroll_speed
	if anim_sprite != null and _has_walk_anim:
		anim_sprite.speed_scale = 0.65
		if anim_sprite.animation != &"walk" or not anim_sprite.is_playing():
			anim_sprite.play(&"walk")

	if (_stroll_dir > 0 and global_position.x >= _stroll_max_x) or (_stroll_dir < 0 and global_position.x <= _stroll_min_x):
		global_position.x = clampf(global_position.x, _stroll_min_x, _stroll_max_x)
		_stroll_dir = -_stroll_dir
		_stroll_pause_timer = randf_range(2.1, 3.4)
		velocity.x = 0.0
		if anim_sprite != null:
			anim_sprite.speed_scale = 1.0
			anim_sprite.play(&"idle")


## Mendekati pemain hingga jarak ayunan tongkat, lalu masuk telegraf emas/merah.
func _process_approach() -> void:
	if _player_ref == null:
		return
	var dx: float = _player_ref.global_position.x - global_position.x
	_face_player()
	if absf(dx) <= attack_range:
		_enter_telegraph()
		return
	velocity.x = float(_facing_dir) * approach_speed


## Memulai jeda ancang-ancang ber-aura emas (Parry) atau merah (Dash menghindar).
func _enter_telegraph() -> void:
	_state = MentorState.TELEGRAPH
	_state_timer = telegraph_duration
	_player_dashed_during_red = false
	velocity.x = 0.0
	_squash = Vector2(1.12, 0.9)
	if _has_attack_anim and anim_sprite != null:
		anim_sprite.animation = &"attack"
		anim_sprite.pause()
		anim_sprite.frame = 0
	if _telegraph_halo != null:
		_telegraph_halo.position = Vector2(36.0, -118.0) if _has_attack_anim else Vector2(-42.0, -82.0)
		_telegraph_halo.visible = true
		_telegraph_halo.modulate = Color(1.0, 0.88, 0.34, 0.95) if _next_is_gold else Color(1.0, 0.34, 0.24, 0.95)
	attack_telegraphed.emit(_next_is_gold)


## Memperbarui denyut aura telegraf agar pemain mudah membaca timing Parry/Dash.
func _update_telegraph_visual() -> void:
	var pulse: float = 0.8 + 0.3 * sin(_anim_time * 26.0)
	if _telegraph_halo != null:
		_telegraph_halo.scale = Vector2(pulse, pulse)
	if anim_sprite != null:
		var c: Color = Color(1.0, 0.86, 0.32, 1.0) if _next_is_gold else Color(0.98, 0.32, 0.24, 1.0)
		anim_sprite.modulate = Color.WHITE.lerp(c, 0.32 + 0.22 * sin(_anim_time * 26.0))


## Melancarkan ayunan tongkat dengan frame lukisan asli (tanpa double-slash) atau fallback sapuan tinta.
func _enter_attack() -> void:
	_state = MentorState.ATTACK
	_state_timer = attack_duration
	if _telegraph_halo != null:
		_telegraph_halo.visible = false
	if anim_sprite != null:
		if _has_attack_anim:
			anim_sprite.animation = &"attack"
			anim_sprite.pause()
			anim_sprite.frame = 1
			# Beri tint merah lembut hanya untuk serangan merah agar mudah dibedakan dari sapuan emas asli
			anim_sprite.modulate = Color.WHITE if _next_is_gold else Color(1.18, 0.72, 0.66, 1.0)
		else:
			anim_sprite.modulate = Color.WHITE

	if not _has_attack_anim:
		var slash_tint: Color = Color(1.0, 0.86, 0.3, 0.95) if _next_is_gold else Color(0.96, 0.28, 0.22, 0.95)
		var slash_pos: Vector2 = global_position + Vector2(float(_facing_dir) * 58.0, -56.0)
		VfxSpawner.spawn_slash_arc(self, slash_pos, _facing_dir, TEX_INK_SLASH, Vector2(0.28, 0.32), -0.65, 0.55, slash_tint, 0.22)
	VfxSpawner.spawn_dust_puff(self, global_position + Vector2(-float(_facing_dir) * 10.0, 0.0), 5, 110.0)
	_squash = Vector2(1.18, 0.86)
	velocity.x = float(_facing_dir) * 260.0

	var dmg_type: DamageInfo.AttackType = DamageInfo.AttackType.GOLD if _next_is_gold else DamageInfo.AttackType.RED
	var dmg: int = gold_attack_damage if _next_is_gold else red_attack_damage
	var info: DamageInfo = DamageInfo.create(
		dmg,
		dmg_type,
		self,
		Vector2(float(_facing_dir) * 230.0, -170.0),
		_next_is_gold,
		not _next_is_gold,
		0.0,
		0.06,
		false,
		&"wood",
		0.55
	)
	if attack_hitbox != null:
		attack_hitbox.activate(info)


## Menutup jendela serangan, cek apakah pemain berhasil menghindari serangan merah, lalu berganti pola.
func _exit_attack() -> void:
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if not _next_is_gold and _player_dashed_during_red:
		dodge_practiced.emit()
	_next_is_gold = not _next_is_gold
	_state = MentorState.IDLE_GUARD
	_cooldown_timer = attack_cooldown
	if _has_attack_anim and anim_sprite != null:
		anim_sprite.modulate = Color.WHITE
		anim_sprite.animation = &"attack"
		anim_sprite.pause()
		anim_sprite.frame = 3
		# Beri sedikit waktu pada pose pulih lalu kembali ke idle saat jeda berikutnya
		get_tree().create_timer(0.22).timeout.connect(func() -> void:
			if is_instance_valid(self) and _state == MentorState.IDLE_GUARD and anim_sprite != null:
				anim_sprite.play(&"idle")
		)


## Memicu efek benturan emas dan stagger ketika serangan emas Sōjirō berhasil di-parry.
func _on_attack_parried(_hurtbox: HurtboxComponent, _info: DamageInfo) -> void:
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if _telegraph_halo != null:
		_telegraph_halo.visible = false
	var clash_pos: Vector2 = global_position + Vector2(float(_facing_dir) * 52.0, -56.0)
	VfxSpawner.spawn_parry_clash_burst(self, clash_pos)
	_state = MentorState.STAGGER
	_state_timer = 1.25
	_squash = Vector2(0.8, 1.22)
	if anim_sprite != null:
		anim_sprite.modulate = Color(0.76, 0.9, 1.0, 1.0)
	parry_practiced.emit()


## Menerima serangan pemain selama latih tanding dan berhenti aman sebelum mati (cegah self-hit).
func _on_damage_received(damage_info: DamageInfo) -> void:
	if not sparring_active or damage_info == null or damage_info.source == self:
		return
	current_hp = maxi(stop_hp_threshold, current_hp - damage_info.amount)
	velocity.x = damage_info.knockback.x * 0.45
	_squash = Vector2(0.82, 1.18)
	EventBus.damage_number_requested.emit(global_position + Vector2(0.0, -96.0), damage_info.amount, Color(1.0, 0.95, 0.84, 1.0))
	EventBus.boss_health_changed.emit(SOJIRO_ID, current_hp, max_hp)

	if current_hp <= stop_hp_threshold:
		stop_sparring()
		sparring_completed.emit()
		return
	if damage_info.stagger_duration > 0.0:
		_state = MentorState.STAGGER
		_state_timer = minf(0.8, damage_info.stagger_duration)
		if attack_hitbox != null:
			attack_hitbox.deactivate()
		if _telegraph_halo != null:
			_telegraph_halo.visible = false


## Mengarahkan hadap Sōjirō menuju posisi pemain (asli PNG menghadap kiri = -1).
func _face_player() -> void:
	if _player_ref == null:
		return
	_facing_dir = 1 if _player_ref.global_position.x >= global_position.x else -1
	_apply_facing()


## Membalik visual dan hitbox Sōjirō sesuai arah hadap (PNG menghadap kiri, jadi scale.x negatif = kanan).
func _apply_facing() -> void:
	if visual_root != null:
		visual_root.scale.x = -float(_facing_dir)


## Menghaluskan squash-stretch dan menjaga sandal Sōjirō selalu rata di permukaan tanah.
func _update_visual_squash(delta: float) -> void:
	if anim_sprite == null:
		return
	_squash = _squash.lerp(Vector2.ONE, clampf(delta * 13.0, 0.0, 1.0))
	anim_sprite.scale = Vector2(0.32 * _squash.x, 0.32 * _squash.y)
	var walk_bob: float = 0.0
	if sparring_active and _state == MentorState.APPROACH and absf(velocity.x) > 40.0 and not _has_walk_anim:
		walk_bob = -absf(sin(_anim_time * 9.5)) * 4.5
	anim_sprite.position.y = -236.0 * anim_sprite.scale.y + walk_bob
	if sparring_active and absf(velocity.x) > 40.0 and not _has_walk_anim:
		anim_sprite.rotation = lerpf(anim_sprite.rotation, -0.04, clampf(delta * 10.0, 0.0, 1.0))
	else:
		anim_sprite.rotation = lerpf(anim_sprite.rotation, 0.0, clampf(delta * 10.0, 0.0, 1.0))
