class_name TrainingDummy
extends CharacterBody2D
## Musuh latihan greybox dengan HP 100, angka damage debug, stagger, dan telegraf warna.

enum DummyState {
	IDLE,
	TELEGRAPH,
	ATTACK,
	STAGGER,
	RESETTING,
}

@export var max_hp: int = 100
@export var passive_mode: bool = false
@export var gravity: float = 1550.0
@export var knockback_friction: float = 1600.0
@export var attack_range: float = 170.0
@export var attack_cooldown: float = 2.2
@export var telegraph_duration: float = 0.65
@export var attack_duration: float = 0.22
@export var respawn_delay: float = 1.2

@onready var body_rect: ColorRect = $VisualRoot/BodyRect
@onready var telegraph_rect: ColorRect = $VisualRoot/TelegraphRect
@onready var attack_visual: ColorRect = $VisualRoot/AttackVisual
@onready var visual_root: Node2D = $VisualRoot
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var attack_hitbox: HitboxComponent = $VisualRoot/AttackHitbox
@onready var hp_label: Label = $HPLabel
@onready var state_label: Label = $StateLabel

var current_hp: int = 100
var _state: DummyState = DummyState.IDLE
var _state_timer: float = 0.0
var _cooldown_timer: float = 1.0
var _next_is_gold: bool = true
var _facing_dir: int = -1
var _player_ref: Node2D = null
var _art_sprite: Sprite2D = null
var _art_base_scale: Vector2 = Vector2(0.28, 0.28)
var _squash: Vector2 = Vector2.ONE


## Menyiapkan kondisi awal dummy, memuat sprite jerami Edo bila tersedia, dan mencari referensi Player.
func _ready() -> void:
	current_hp = max_hp
	if hurtbox != null:
		hurtbox.damage_received.connect(_on_damage_received)
	if attack_visual != null:
		attack_visual.visible = false
	if telegraph_rect != null:
		telegraph_rect.visible = false
	_setup_straw_art()
	_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	_refresh_labels()


## Memuat ilustrasi boneka jerami tradisional Edo bila tersedia untuk menggantikan kotak polos.
func _setup_straw_art() -> void:
	var art_path: String = "res://assets/art/environments/mountain_hut/training_dummy_straw.png"
	if not ResourceLoader.exists(art_path):
		return
	var spr: Sprite2D = Sprite2D.new()
	spr.name = "StrawDummySprite"
	spr.texture = load(art_path) as Texture2D
	spr.scale = _art_base_scale
	# Kaki kayu pada PNG berada di bawah (tinggi 420 -> offset ~210); dasar hitbox dummy di y=+38
	spr.position = Vector2(0.0, 38.0 - 208.0 * _art_base_scale.y)
	if visual_root != null:
		visual_root.add_child(spr)
	else:
		add_child(spr)
	_art_sprite = spr
	if body_rect != null:
		body_rect.visible = false
	VfxSpawner.add_ground_shadow(self, 78.0, 38.0)


## Mengatur warna tint sprite boneka jerami atau kotak polos fallback.
func _set_body_tint(color: Color) -> void:
	if _art_sprite != null:
		_art_sprite.modulate = color
	elif body_rect != null:
		body_rect.color = color


## Memperbarui gravitasi, knockback, dan siklus serangan ber-telegraf warna.
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = move_toward(velocity.x, 0.0, knockback_friction * delta)
	move_and_slide()
	if _art_sprite != null:
		_squash = _squash.lerp(Vector2.ONE, clampf(delta * 14.0, 0.0, 1.0))
		_art_sprite.scale = Vector2(_art_base_scale.x * _squash.x, _art_base_scale.y * _squash.y)
		_art_sprite.position.y = 38.0 - 208.0 * _art_sprite.scale.y

	if _player_ref == null:
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D

	match _state:
		DummyState.IDLE:
			_process_idle(delta)
		DummyState.TELEGRAPH:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_attack()
		DummyState.ATTACK:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_exit_attack()
		DummyState.STAGGER:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_idle()
		DummyState.RESETTING:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_reset_dummy()


## Memberi kondisi stagger (dari heavy attack atau parry) dan membatalkan serangan aktif.
func apply_stagger(duration: float) -> void:
	if _state == DummyState.RESETTING or duration <= 0.0:
		return
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if attack_visual != null:
		attack_visual.visible = false
	if telegraph_rect != null:
		telegraph_rect.visible = false
	_state = DummyState.STAGGER
	_state_timer = duration
	_set_body_tint(Color(0.68, 0.78, 1.0, 1.0))
	_refresh_labels()


## Menunggu hingga cooldown habis dan Player berada dalam jarak serang (dilewati saat mode pasif).
func _process_idle(delta: float) -> void:
	if passive_mode:
		return
	_cooldown_timer = maxf(0.0, _cooldown_timer - delta)
	if _cooldown_timer > 0.0 or _player_ref == null:
		return
	var dist_x: float = absf(_player_ref.global_position.x - global_position.x)
	var dist_y: float = absf(_player_ref.global_position.y - global_position.y)
	if dist_x <= attack_range and dist_y <= 120.0:
		_facing_dir = 1 if _player_ref.global_position.x >= global_position.x else -1
		visual_root.scale.x = float(_facing_dir)
		_enter_telegraph()


## Memulai fase telegraf dengan kode warna EMAS (parry) atau MERAH (unblockable).
func _enter_telegraph() -> void:
	_state = DummyState.TELEGRAPH
	_state_timer = telegraph_duration
	if telegraph_rect != null:
		telegraph_rect.color = Color(1.0, 0.84, 0.2, 1.0) if _next_is_gold else Color(0.95, 0.22, 0.22, 1.0)
		telegraph_rect.visible = _art_sprite == null
	_set_body_tint(Color(1.22, 1.02, 0.55, 1.0) if _next_is_gold else Color(1.22, 0.58, 0.52, 1.0))
	_refresh_labels()


## Mengaktifkan hitbox serangan sesuai warna telegraf lalu berganti warna untuk giliran berikut.
func _enter_attack() -> void:
	_state = DummyState.ATTACK
	_state_timer = attack_duration
	if telegraph_rect != null:
		telegraph_rect.visible = false

	var atk_type: DamageInfo.AttackType = DamageInfo.AttackType.GOLD if _next_is_gold else DamageInfo.AttackType.RED
	var is_parryable: bool = _next_is_gold
	var is_unblockable: bool = not _next_is_gold
	var info: DamageInfo = DamageInfo.create(
		6 if _next_is_gold else 10,
		atk_type,
		self,
		Vector2(float(_facing_dir) * 260.0, -220.0),
		is_parryable,
		is_unblockable,
		0.0,
		0.06,
		false
	)

	if attack_hitbox != null:
		attack_hitbox.activate(info)
	if attack_visual != null:
		attack_visual.color = Color(1.0, 0.85, 0.2, 0.85) if _next_is_gold else Color(0.95, 0.22, 0.22, 0.85)
		attack_visual.visible = true
	_squash = Vector2(1.18, 0.86)
	_next_is_gold = not _next_is_gold
	_refresh_labels()


## Menutup jendela serangan dan kembali ke mode siaga.
func _exit_attack() -> void:
	if attack_hitbox != null:
		attack_hitbox.deactivate()
	if attack_visual != null:
		attack_visual.visible = false
	_enter_idle()


## Mengembalikan visual dummy ke warna dasar dan memulai jeda cooldown berikutnya.
func _enter_idle() -> void:
	_state = DummyState.IDLE
	_cooldown_timer = attack_cooldown
	_set_body_tint(Color.WHITE if _art_sprite != null else Color(0.62, 0.42, 0.38, 1.0))
	_refresh_labels()


## Mengisi kembali HP dummy ke 100 setelah kalah di arena latihan.
func _reset_dummy() -> void:
	current_hp = max_hp
	if hurtbox != null:
		hurtbox.is_invincible = false
	_enter_idle()


## Menerima damage dari Player, memunculkan angka damage debug, dan menerapkan knockback.
func _on_damage_received(damage_info: DamageInfo) -> void:
	if _state == DummyState.RESETTING:
		return
	current_hp = maxi(0, current_hp - damage_info.amount)
	_squash = Vector2(0.82, 1.18)
	VfxSpawner.spawn_hit_burst(self, global_position + Vector2(0.0, -10.0), Color(0.86, 0.72, 0.42, 1.0), 8)

	var dmg_color: Color = Color(1.0, 0.72, 0.25, 1.0) if damage_info.attack_type == DamageInfo.AttackType.HEAVY else Color(1.0, 0.96, 0.9, 1.0)
	EventBus.damage_number_requested.emit(global_position + Vector2(0.0, -56.0), damage_info.amount, dmg_color)

	if current_hp <= 0:
		if attack_hitbox != null:
			attack_hitbox.deactivate()
		if attack_visual != null:
			attack_visual.visible = false
		if telegraph_rect != null:
			telegraph_rect.visible = false
		_state = DummyState.RESETTING
		_state_timer = respawn_delay
		_set_body_tint(Color(0.5, 0.48, 0.46, 0.65))
		_refresh_labels()
		return

	if damage_info.stagger_duration > 0.0:
		apply_stagger(damage_info.stagger_duration)
	else:
		_refresh_labels()


## Memperbarui teks HP dan state di atas kepala dummy.
func _refresh_labels() -> void:
	if hp_label != null:
		hp_label.text = "Dummy HP: %d / %d" % [current_hp, max_hp]
	if state_label != null:
		match _state:
			DummyState.IDLE:
				state_label.text = "LATIHAN DASAR (J / K)" if passive_mode else "SIAGA"
			DummyState.TELEGRAPH:
				state_label.text = "TELEGRAF: EMAS (PARRY)" if _next_is_gold else "TELEGRAF: MERAH (HINDARI)"
			DummyState.ATTACK:
				state_label.text = "SERANG"
			DummyState.STAGGER:
				state_label.text = "STAGGER!"
			DummyState.RESETTING:
				state_label.text = "KALAH (RESET...)"
