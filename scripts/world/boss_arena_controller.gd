class_name BossArenaController
extends Node2D
## Mengatur trigger masuk arena, penguncian pintu, modifikasi arena per fase, dan reset kuil.

enum EruptionPhase {
	COOLDOWN,
	TELEGRAPH,
	ERUPT,
}

@export var boss_node_path: NodePath
@export var health_bar_path: NodePath
@export var shrine_path: NodePath
@export var moving_hazard_enabled: bool = false
@export var erupting_hazard_enabled: bool = false
@export var hazard_min_x: float = 2480.0
@export var hazard_max_x: float = 3420.0
@export var hazard_move_speed: float = 140.0
@export var hazard_damage: int = 16
@export var hazard_interval: float = 2.6
@export var hazard_telegraph_duration: float = 0.75
@export var hazard_eruption_duration: float = 0.65

@onready var entry_trigger: Area2D = $EntryTrigger
@onready var entrance_door: StaticBody2D = $EntranceDoor
@onready var exit_door: StaticBody2D = $ExitDoor
@onready var hazard_zone: HitboxComponent = $ArenaHazardZone
@onready var hazard_visual: Node2D = get_node_or_null("ArenaHazardZone/Visual") as Node2D
@onready var arena_pillar: ArenaPillar = $ArenaPillar
@onready var status_label: Label = $ArenaStatusLabel

var _boss: BossBase = null
var _health_bar: BossHealthBar = null
var _shrine: ShrineCheckpoint = null
var _encounter_active: bool = false
var _encounter_cleared: bool = false
var _hazard_active: bool = false
var _hazard_dir: float = 1.0
var _eruption_phase: EruptionPhase = EruptionPhase.COOLDOWN
var _eruption_timer: float = 0.0
var _eruption_telegraph_glow: Sprite2D = null
var _eruption_embers: CPUParticles2D = null
var _player_ref: Node2D = null


## Menghubungkan referensi bos, bar HP, pintu, bahaya fase, dan kuil checkpoint.
func _ready() -> void:
	_boss = get_node_or_null(boss_node_path) as BossBase
	_health_bar = get_node_or_null(health_bar_path) as BossHealthBar
	_shrine = get_node_or_null(shrine_path) as ShrineCheckpoint

	if entry_trigger != null:
		entry_trigger.body_entered.connect(_on_entry_body_entered)
	if _boss != null:
		_boss.arena_modifier_requested.connect(_on_boss_arena_modifier)
		_boss.defeated.connect(_on_boss_finished)
		_boss.fled.connect(_on_boss_finished)
		if _health_bar != null and _boss.boss_data != null:
			_health_bar.set_boss_title(_boss.boss_data.display_name)
	if _shrine != null:
		_shrine.shrine_activated.connect(_on_shrine_activated)
	EventBus.player_died.connect(_on_player_died)

	_set_doors_locked(false)
	_setup_eruption_fx()
	_set_hazard_active(false)
	if hazard_zone != null:
		hazard_zone.blocked_by_world = false
	if status_label != null:
		status_label.text = ""
	_player_ref = get_tree().get_first_node_in_group("player") as Node2D


## Menyiapkan efek telegraf bara retakan tanah & semburan partikel vertikal untuk letusan api arena.
func _setup_eruption_fx() -> void:
	if hazard_zone == null:
		return
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.72, 0.24, 0.92))
	grad.add_point(0.55, Color(0.95, 0.26, 0.14, 0.55))
	grad.set_color(grad.get_point_count() - 1, Color(0.2, 0.05, 0.04, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 160
	tex.height = 40
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.gradient = grad

	var glow: Sprite2D = Sprite2D.new()
	glow.name = "EruptionTelegraphGlow"
	glow.texture = tex
	glow.position = Vector2(0.0, -4.0)
	glow.visible = false
	glow.z_index = 2
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	hazard_zone.add_child(glow)
	_eruption_telegraph_glow = glow

	var embers: CPUParticles2D = CPUParticles2D.new()
	embers.name = "EruptionEmbers"
	embers.position = Vector2(0.0, -4.0)
	embers.emitting = false
	embers.amount = 34
	embers.lifetime = 0.65
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(46.0, 6.0)
	embers.direction = Vector2(0.0, -1.0)
	embers.spread = 22.0
	embers.initial_velocity_min = 180.0
	embers.initial_velocity_max = 460.0
	embers.gravity = Vector2(0.0, 260.0)
	embers.scale_amount_min = 3.0
	embers.scale_amount_max = 7.0
	embers.z_index = 4
	var egrad: Gradient = Gradient.new()
	egrad.set_color(0, Color(1.0, 0.88, 0.42, 0.96))
	egrad.add_point(0.5, Color(0.95, 0.34, 0.14, 0.85))
	egrad.set_color(egrad.get_point_count() - 1, Color(0.18, 0.08, 0.06, 0.0))
	embers.color_ramp = egrad
	hazard_zone.add_child(embers)
	_eruption_embers = embers


## Menggerakkan bahaya lantai (letusan vertikal dari tanah atau mode geser lama).
func _physics_process(delta: float) -> void:
	if not _hazard_active or hazard_zone == null:
		return
	if erupting_hazard_enabled:
		_process_eruption_cycle(delta)
		return
	if not moving_hazard_enabled:
		return
	hazard_zone.position.x += _hazard_dir * hazard_move_speed * delta
	if hazard_zone.position.x >= hazard_max_x:
		hazard_zone.position.x = hazard_max_x
		_hazard_dir = -1.0
	elif hazard_zone.position.x <= hazard_min_x:
		hazard_zone.position.x = hazard_min_x
		_hazard_dir = 1.0


## Menjalankan siklus letusan api keluar vertikal dari tanah: COOLDOWN -> TELEGRAPH -> ERUPT.
func _process_eruption_cycle(delta: float) -> void:
	_eruption_timer -= delta
	match _eruption_phase:
		EruptionPhase.COOLDOWN:
			if _eruption_timer <= 0.0:
				_begin_eruption_telegraph()
		EruptionPhase.TELEGRAPH:
			var t: float = 1.0 - clampf(_eruption_timer / maxf(0.05, hazard_telegraph_duration), 0.0, 1.0)
			if _eruption_telegraph_glow != null:
				var pulse: float = 0.8 + 0.35 * sin(t * 28.0)
				_eruption_telegraph_glow.scale = Vector2(0.7 + 0.55 * t, pulse)
				_eruption_telegraph_glow.modulate.a = 0.35 + 0.65 * t
			if _eruption_timer <= 0.0:
				_begin_eruption_blast()
		EruptionPhase.ERUPT:
			var e_t: float = 1.0 - clampf(_eruption_timer / maxf(0.05, hazard_eruption_duration), 0.0, 1.0)
			if hazard_visual != null:
				# Menyembur cepat ke atas lalu menyusut kembali ke dalam tanah
				var h_scale: float = clampf(e_t / 0.18, 0.0, 1.0) if e_t < 0.18 else clampf((1.0 - e_t) / 0.28, 0.0, 1.0)
				hazard_visual.scale = Vector2(0.85 + 0.22 * sin(e_t * 36.0), maxf(0.02, h_scale * 1.15))
			if _eruption_timer <= 0.0:
				_end_eruption_blast()


## Memilih titik X baru di dalam arena lalu menampilkan retakan bara peringatan di tanah.
func _begin_eruption_telegraph() -> void:
	if _player_ref == null:
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	var target_x: float = randf_range(hazard_min_x, hazard_max_x)
	if _player_ref != null and _player_ref.global_position.x >= hazard_min_x - 80.0 and _player_ref.global_position.x <= hazard_max_x + 80.0:
		# Arahkan di sekitar posisi pemain dengan variasi agar tetap adil dihindari
		target_x = clampf(_player_ref.global_position.x + randf_range(-130.0, 130.0), hazard_min_x, hazard_max_x)
	hazard_zone.position.x = target_x
	_eruption_phase = EruptionPhase.TELEGRAPH
	_eruption_timer = hazard_telegraph_duration
	hazard_zone.deactivate()
	if hazard_visual != null:
		hazard_visual.visible = false
	if _eruption_telegraph_glow != null:
		_eruption_telegraph_glow.visible = true
	if _eruption_embers != null:
		_eruption_embers.initial_velocity_min = 60.0
		_eruption_embers.initial_velocity_max = 150.0
		_eruption_embers.emitting = true


## Meletuskan pilar api lurus ke atas dari tanah dan mengaktifkan hitbox vertikal.
func _begin_eruption_blast() -> void:
	_eruption_phase = EruptionPhase.ERUPT
	_eruption_timer = hazard_eruption_duration
	if _eruption_telegraph_glow != null:
		_eruption_telegraph_glow.visible = false
	if hazard_visual != null:
		hazard_visual.visible = true
		hazard_visual.scale = Vector2(1.0, 0.08)
	if _eruption_embers != null:
		_eruption_embers.initial_velocity_min = 240.0
		_eruption_embers.initial_velocity_max = 520.0
		_eruption_embers.emitting = true
	var info: DamageInfo = DamageInfo.create(hazard_damage, DamageInfo.AttackType.RED, self, Vector2(0.0, -340.0), false, true, 0.0, 0.06, false)
	hazard_zone.activate(info)
	EventBus.camera_shake_requested.emit(5.5, 0.14)


## Mengakhiri letusan api dan masuk jeda beberapa detik sebelum letusan berikutnya.
func _end_eruption_blast() -> void:
	_eruption_phase = EruptionPhase.COOLDOWN
	_eruption_timer = hazard_interval
	hazard_zone.deactivate()
	if hazard_visual != null:
		hazard_visual.visible = false
		hazard_visual.scale = Vector2.ONE
	if _eruption_embers != null:
		_eruption_embers.emitting = false


## Memicu penguncian pintu dan mulai pertarungan ketika Player masuk trigger.
func _on_entry_body_entered(body: Node2D) -> void:
	if _encounter_active or _encounter_cleared:
		return
	if not (body is Player):
		return
	if _boss == null or _boss.boss_data == null:
		return
	if not GameState.meets_boss_requirements(_boss.boss_data):
		if status_label != null:
			status_label.text = "Syarat masuk belum terpenuhi (%d bagian diperlukan)" % _boss.boss_data.required_restored_parts
		return

	_encounter_active = true
	_set_doors_locked(true)
	if status_label != null:
		status_label.text = "ARENA TERKUNCI — Pancing bos menabrak pilar untuk momen terbuka!"
	_boss.start_encounter()


## Mengaktifkan modifikasi arena (zona bahaya lantai) sesuai konfigurasi BossPhaseData.
func _on_boss_arena_modifier(phase_number: int, phase_data: BossPhaseData) -> void:
	var hazard_on: bool = phase_data != null and phase_data.enable_arena_hazards
	_set_hazard_active(hazard_on)
	if status_label != null:
		var mod_name: String = String(phase_data.arena_modifier_tag) if phase_data != null else ""
		status_label.text = "FASE %d AKTIF! Modifikasi Arena: %s" % [phase_number, mod_name if not mod_name.is_empty() else "Standar"]


## Membuka kembali pintu arena, pilar arena, dan mematikan bahaya setelah bos kalah atau kabur.
func _on_boss_finished(_boss_data: BossData) -> void:
	_encounter_active = false
	_encounter_cleared = true
	_set_doors_locked(false)
	_set_hazard_active(false)
	if arena_pillar != null:
		arena_pillar.set_open(true)
	if status_label != null:
		status_label.text = "Pertarungan selesai! Pintu terbuka. Gunakan Kuil [E] untuk uji ulang."


## Mereset arena dan bos ketika Player gugur selama pertarungan aktif.
func _on_player_died() -> void:
	if not _encounter_active:
		return
	_reset_arena_state(false)
	if status_label != null:
		status_label.text = "Player gugur — pintu terbuka & bos direset. Masuk lagi untuk bertarung."


## Mereset arena dan bos ketika Player beristirahat di Kuil terdekat.
func _on_shrine_activated(_shrine_id: StringName) -> void:
	_reset_arena_state(true)
	if status_label != null:
		status_label.text = "Arena direset — masuk kembali untuk mengulang Bos Uji"


## Membuka pintu, mematikan bahaya, menyembunyikan bar HP, dan mengembalikan bos ke kondisi awal.
func _reset_arena_state(reset_cleared: bool) -> void:
	_encounter_active = false
	if reset_cleared:
		_encounter_cleared = false
	_set_doors_locked(false)
	_set_hazard_active(false)
	if arena_pillar != null:
		arena_pillar.reset_pillar()
	if _boss != null:
		_boss.set_physics_process(true)
		_boss.modulate.a = 1.0
		_boss.reset_encounter()
		if _boss.boss_data != null:
			EventBus.boss_encounter_finished.emit(_boss.boss_data.id)


## Membuka atau mengunci collider serta tampilan pintu masuk dan keluar arena.
func _set_doors_locked(locked: bool) -> void:
	for door: StaticBody2D in [entrance_door, exit_door]:
		if door == null:
			continue
		door.visible = locked
		for child: Node in door.get_children():
			if child is CollisionShape2D:
				(child as CollisionShape2D).set_deferred("disabled", not locked)


## Menyalakan atau mematikan zona bahaya lantai pada fase lanjutan.
func _set_hazard_active(active: bool) -> void:
	_hazard_active = active
	if erupting_hazard_enabled:
		if _eruption_telegraph_glow != null:
			_eruption_telegraph_glow.visible = false
		if _eruption_embers != null:
			_eruption_embers.emitting = false
		if hazard_visual != null:
			hazard_visual.visible = false
			hazard_visual.scale = Vector2.ONE
		if hazard_zone != null:
			hazard_zone.deactivate()
		_eruption_phase = EruptionPhase.COOLDOWN
		_eruption_timer = 0.8 if active else 0.0
		return
	if hazard_visual != null:
		hazard_visual.visible = active
	if hazard_zone == null:
		return
	if active:
		var info: DamageInfo = DamageInfo.create(hazard_damage, DamageInfo.AttackType.NORMAL, self, Vector2(0.0, -280.0), false, true, 0.0, 0.05, false)
		hazard_zone.activate(info)
	else:
		hazard_zone.deactivate()
