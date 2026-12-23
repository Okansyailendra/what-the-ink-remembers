class_name PlayerResources
extends Node
## Mengelola resource Tenaga, Kegare (stub P3), dan penyembuhan Hyotan.

signal resources_changed(tenaga: float, kegare: float)
signal hyotan_changed(charges: int, max_charges: int)
signal kegare_tier_changed(tier_name: String)
signal amuk_triggered
signal heal_started
signal heal_completed
signal heal_interrupted

const KEGARE_DECAY_PER_SEC_HERO: float = 6.0
const AMUK_LOCKOUT_DURATION: float = 6.0
const AMUK_RESET_KEGARE: float = 40.0
const AMUK_HP_PENALTY: int = 15

var config: PlayerConfig
var health: PlayerHealth
var owner_body: CharacterBody2D

var tenaga: float = 0.0
var kegare: float = 0.0
var hyotan_charges: int = 3
var max_hyotan_charges: int = 3

var is_healing: bool = false
var is_amuk: bool = false
var _heal_timer: float = 0.0
var _amuk_timer: float = 0.0
var _last_kegare_tier: String = "NORMAL"


## Menginisialisasi kapasitas resource dari PlayerConfig dan menyambungkan sinyal luka.
func setup(p_owner: CharacterBody2D, p_config: PlayerConfig, p_health: PlayerHealth) -> void:
	owner_body = p_owner
	config = p_config
	health = p_health
	max_hyotan_charges = mini(6, config.hyotan_max_charges + GameState.bonus_hyotan_charges)
	hyotan_charges = max_hyotan_charges
	tenaga = 0.0
	kegare = 0.0
	if health != null and not health.damaged.is_connected(_on_player_damaged):
		health.damaged.connect(_on_player_damaged)
	_emit_resources()
	_emit_hyotan()


## Memproses hitung mundur penyembuhan Hyotan, peluruhan Kegare mode Pahlawan, dan status Amuk.
func _physics_process(delta: float) -> void:
	if is_amuk:
		_amuk_timer -= delta
		if _amuk_timer <= 0.0:
			is_amuk = false
			_amuk_timer = 0.0
			_check_kegare_tier_changed()

	# Saat berada di mode Pahlawan, Kegare turun 6 per detik
	if not BodyPartManager.is_yokai_mode and kegare > 0.0:
		kegare = maxf(0.0, kegare - KEGARE_DECAY_PER_SEC_HERO * delta)
		_emit_resources()
		_check_kegare_tier_changed()

	if not is_healing:
		return
	if owner_body == null or not owner_body.is_on_floor():
		interrupt_heal()
		return
	_heal_timer -= delta
	if _heal_timer <= 0.0:
		_complete_heal()


## Memulai proses minum Hyotan bila syarat isi, HP, dan pijakan terpenuhi.
func try_start_heal() -> bool:
	if is_healing or config == null or health == null or owner_body == null:
		return false
	if hyotan_charges <= 0:
		return false
	if health.current_hp >= health.max_hp:
		return false
	if not owner_body.is_on_floor():
		return false
	is_healing = true
	_heal_timer = config.hyotan_cast_duration
	heal_started.emit()
	return true


## Membatalkan penyembuhan Hyotan sebelum selesai tanpa membuang isi.
func interrupt_heal() -> void:
	if not is_healing:
		return
	is_healing = false
	_heal_timer = 0.0
	heal_interrupted.emit()


## Menambah Tenaga hingga batas maksimal dari PlayerConfig.
func add_tenaga(amount: float) -> void:
	if config == null or amount <= 0.0:
		return
	tenaga = minf(config.max_tenaga, tenaga + amount)
	_emit_resources()


## Mengurangi Tenaga untuk jurus mode Pahlawan (mengembalikan false jika tidak cukup).
func spend_tenaga(amount: float) -> bool:
	if tenaga < amount:
		return false
	tenaga = maxf(0.0, tenaga - amount)
	_emit_resources()
	return true


## Mengatur nilai Kegare secara langsung dan mengevaluasi 4 ambang termasuk Amuk.
func set_kegare(value: float) -> void:
	if config == null:
		return
	kegare = clampf(value, 0.0, config.max_kegare)
	if kegare >= config.max_kegare:
		_trigger_amuk()
	else:
		_emit_resources()
		_check_kegare_tier_changed()


## Menambah nilai Kegare hingga batas maksimal dan memicu Amuk pada nilai 100.
func add_kegare(amount: float) -> void:
	if config == null or amount == 0.0:
		return
	set_kegare(kegare + amount)


## Mengembalikan nama ambang Kegare aktif (NORMAL / GELISAH / LUAP / AMUK).
func get_kegare_tier_name() -> String:
	if is_amuk:
		return "AMUK"
	if kegare >= 80.0:
		return "LUAP"
	if kegare >= 50.0:
		return "GELISAH"
	return "NORMAL"


## Mengembalikan pengali damage berdasarkan ambang Kegare (+10% Gelisah, +20% Luap).
func get_damage_multiplier() -> float:
	if kegare >= 80.0:
		return 1.2
	if kegare >= 50.0:
		return 1.1
	return 1.0


## Mengembalikan pengali damage yang diterima pemain (+25% di ambang Luap).
func get_damage_taken_multiplier() -> float:
	return 1.25 if kegare >= 80.0 else 1.0


## Mengecek apakah jurus mode Pahlawan sedang dikunci akibat status Amuk.
func is_hero_ability_locked() -> bool:
	return is_amuk


## Memicu status Amuk (6 detik kunci jurus Pahlawan, -15 HP, lalu Kegare turun ke 40).
func _trigger_amuk() -> void:
	is_amuk = true
	_amuk_timer = AMUK_LOCKOUT_DURATION
	kegare = AMUK_RESET_KEGARE
	if health != null:
		health.lose_hp(AMUK_HP_PENALTY)
	_emit_resources()
	_check_kegare_tier_changed()
	amuk_triggered.emit()


## Memancarkan sinyal hanya saat ambang Kegare benar-benar berganti.
func _check_kegare_tier_changed() -> void:
	var tier: String = get_kegare_tier_name()
	if tier != _last_kegare_tier:
		_last_kegare_tier = tier
		kegare_tier_changed.emit(tier)


## Mengisi ulang seluruh muatan Hyotan (misalnya saat beristirahat di Kuil atau reset latihan).
func refill_hyotan() -> void:
	hyotan_charges = max_hyotan_charges
	_emit_hyotan()


## Menambahkan kapasitas bonus Hyotan permanen (disimpan di GameState agar terbawa ke bab berikutnya).
func grant_bonus_hyotan(amount: int = 1) -> void:
	if amount <= 0:
		return
	GameState.bonus_hyotan_charges = mini(3, GameState.bonus_hyotan_charges + amount)
	var base_max: int = config.hyotan_max_charges if config != null else 3
	max_hyotan_charges = mini(6, base_max + GameState.bonus_hyotan_charges)
	hyotan_charges = max_hyotan_charges
	_emit_hyotan()


## Menyelesaikan proses Hyotan dan memulihkan Ruas Tinta.
func _complete_heal() -> void:
	is_healing = false
	_heal_timer = 0.0
	hyotan_charges = maxi(0, hyotan_charges - 1)
	if health != null and config != null:
		health.heal(config.hyotan_heal_amount)
	_emit_hyotan()
	heal_completed.emit()


## Memutus penyembuhan seketika apabila pemain menerima serangan.
func _on_player_damaged(_damage_info: DamageInfo) -> void:
	interrupt_heal()


## Memancarkan pembaruan Tenaga dan Kegare ke HUD debug dan EventBus.
func _emit_resources() -> void:
	resources_changed.emit(tenaga, kegare)
	EventBus.player_resources_changed.emit(tenaga, kegare)


## Memancarkan pembaruan jumlah isi Hyotan ke HUD debug dan EventBus.
func _emit_hyotan() -> void:
	hyotan_changed.emit(hyotan_charges, max_hyotan_charges)
	EventBus.player_hyotan_changed.emit(hyotan_charges, max_hyotan_charges)
