class_name PlayerHealth
extends Node
## Mengelola HP berbasis angka dan jendela kebal (i-frame) setelah menerima serangan.

signal hp_changed(current_hp: int, max_hp: int)
signal damaged(damage_info: DamageInfo)
signal died

var config: PlayerConfig
var hurtbox: HurtboxComponent
var owner_body: CharacterBody2D

var current_hp: int = 100
var max_hp: int = 100

var _hurt_iframe_timer: float = 0.0
var _dash_invincible: bool = false


## Menginisialisasi HP awal dari PlayerConfig dan menghubungkan sinyal hurtbox.
func setup(p_owner: CharacterBody2D, p_config: PlayerConfig, p_hurtbox: HurtboxComponent) -> void:
	owner_body = p_owner
	config = p_config
	hurtbox = p_hurtbox
	max_hp = mini(config.starting_hp, config.max_hp_cap)
	current_hp = max_hp
	if hurtbox != null and not hurtbox.damage_received.is_connected(_on_damage_received):
		hurtbox.damage_received.connect(_on_damage_received)
	_emit_hp()


## Memperbarui timer kebal setiap frame fisika.
func _physics_process(delta: float) -> void:
	if _hurt_iframe_timer > 0.0:
		_hurt_iframe_timer = maxf(0.0, _hurt_iframe_timer - delta)
		_sync_invincibility()


## Mengatur status kebal sementara dari kemampuan dash.
func set_dash_invincible(active: bool) -> void:
	_dash_invincible = active
	_sync_invincibility()


## Memulihkan sejumlah HP tanpa melewati batas maksimal saat ini.
func heal(amount: int) -> void:
	if amount <= 0:
		return
	current_hp = mini(current_hp + amount, max_hp)
	_emit_hp()


## Menaikkan batas HP maksimal pemain (mis. dari item atau upgrade) hingga max_hp_cap.
func increase_max_hp(bonus: int, heal_new_amount: bool = true) -> void:
	if bonus <= 0 or config == null:
		return
	max_hp = mini(max_hp + bonus, config.max_hp_cap)
	if heal_new_amount:
		current_hp = mini(current_hp + bonus, max_hp)
	_emit_hp()


## Mengatur ulang HP ke kondisi penuh saat respawn di arena latihan.
func reset_health() -> void:
	current_hp = max_hp
	_hurt_iframe_timer = 0.0
	_dash_invincible = false
	_sync_invincibility()
	_emit_hp()


## Mengecek apakah pemain sedang dalam periode kebal pasca terkena serangan.
func is_hurt_invincible() -> bool:
	return _hurt_iframe_timer > 0.0


## Mengurangi HP secara langsung (mis. penalti Amuk Kegare 100).
func lose_hp(amount: int) -> void:
	if amount <= 0 or current_hp <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	if owner_body != null:
		EventBus.damage_number_requested.emit(owner_body.global_position + Vector2(0.0, -56.0), amount, Color(0.95, 0.28, 0.25, 1.0))
	_emit_hp()
	if current_hp <= 0:
		died.emit()


## Alias kompatibilitas bila ada skrip lama yang memanggil lose_ruas.
func lose_ruas(amount: int) -> void:
	lose_hp(amount)


## Menangani serangan masuk menggunakan angka damage aktual dari DamageInfo.
func _on_damage_received(damage_info: DamageInfo) -> void:
	if current_hp <= 0 or config == null:
		return
	var raw_damage: int = maxi(1, damage_info.amount)
	var dmg_mult: float = 1.0
	var res: PlayerResources = owner_body.get_node_or_null("PlayerResources") as PlayerResources if owner_body != null else null
	if res != null:
		dmg_mult = res.get_damage_taken_multiplier()
	var final_damage: int = maxi(1, roundi(float(raw_damage) * dmg_mult))

	current_hp = maxi(0, current_hp - final_damage)
	_hurt_iframe_timer = config.hurt_iframe_duration
	_sync_invincibility()
	if owner_body != null:
		EventBus.damage_number_requested.emit(owner_body.global_position + Vector2(0.0, -56.0), final_damage, Color(1.0, 0.34, 0.28, 1.0))
	_emit_hp()
	damaged.emit(damage_info)
	EventBus.camera_shake_requested.emit(config.screen_shake_intensity, config.screen_shake_duration)

	if current_hp <= 0:
		died.emit()


## Menyinkronkan flag kebal pada hurtbox dari sumber dash maupun pasca-luka.
func _sync_invincibility() -> void:
	if hurtbox != null:
		hurtbox.is_invincible = _dash_invincible or (_hurt_iframe_timer > 0.0)


## Memancarkan pembaruan HP secara lokal dan melalui EventBus.
func _emit_hp() -> void:
	hp_changed.emit(current_hp, max_hp)
	EventBus.player_health_changed.emit(current_hp, max_hp)
