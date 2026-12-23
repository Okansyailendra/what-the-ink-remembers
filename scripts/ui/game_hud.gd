class_name GameHUD
extends CanvasLayer
## HUD visual bergaya tinta washi: Bar HP angka, Hyotan, bar Tenaga/Kegare, dan petunjuk kontrol.

const TEX_HYOTAN_FULL: Texture2D = preload("res://assets/art/items/hyotan_full.png")
const TEX_HYOTAN_EMPTY: Texture2D = preload("res://assets/art/items/hyotan_empty.png")
const TEX_ICON_CAKAR_ONI: Texture2D = preload("res://assets/art/ui/skills/icon_cakar_oni.png")
const TEX_ICON_OFUDA_SEGEL: Texture2D = preload("res://assets/art/ui/skills/icon_ofuda_segel.png")

@onready var hp_bar: TextureProgressBar = $RootMargin/MainVBox/TopCluster/BarsColumn/HPStack/HPBar
@onready var hp_lag_bar: TextureProgressBar = $RootMargin/MainVBox/TopCluster/BarsColumn/HPStack/HPLagBar
@onready var hp_current_label: Label = $RootMargin/MainVBox/TopCluster/BarsColumn/HPHeader/HPCurrentLabel
@onready var hp_max_label: Label = $RootMargin/MainVBox/TopCluster/BarsColumn/HPHeader/HPMaxLabel
@onready var hyotan_row: HBoxContainer = $RootMargin/MainVBox/TopCluster/BarsColumn/HPHeader/HyotanRow
@onready var tenaga_bar: TextureProgressBar = $RootMargin/MainVBox/TopCluster/BarsColumn/ResourceRow/TenagaWrap/TenagaBar
@onready var kegare_bar: TextureProgressBar = $RootMargin/MainVBox/TopCluster/BarsColumn/ResourceRow/KegareWrap/KegareBar
@onready var state_label: Label = $RootMargin/MainVBox/StateLabel

var _last_hp: int = 100
var _last_max_hp: int = 100
var _last_hyotan: int = 3
var _last_max_hyotan: int = 3
var _hp_lag_value: float = 100.0
var _hp_pulse_time: float = 0.0
var _skill_icon: TextureRect = null
var _skill_name_label: Label = null
var _skill_meta_label: Label = null
var _skill_cd_rect: ColorRect = null


## Menyambungkan sinyal status pemain dari EventBus dan membangun slot HUD Skill aktif.
func _ready() -> void:
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.player_resources_changed.connect(_on_resources_changed)
	EventBus.player_hyotan_changed.connect(_on_hyotan_changed)
	EventBus.player_state_changed.connect(_on_state_changed)
	EventBus.mode_switched.connect(_on_skill_status_changed)
	EventBus.body_part_restored.connect(_on_skill_status_changed)
	BodyPartManager.part_pin_changed.connect(_on_skill_status_changed)
	_refresh_hp_bar(_last_hp, _last_max_hp)
	_rebuild_icons(hyotan_row, _last_hyotan, _last_max_hyotan, TEX_HYOTAN_FULL, TEX_HYOTAN_EMPTY, Vector2(22.0, 32.0))
	_setup_skill_slot()
	_refresh_skill_slot()


## Memperbarui efek lag HP, warna peringatan nyawa rendah, dan overlay cooldown Skill tiap frame.
func _process(delta: float) -> void:
	_hp_pulse_time += delta
	if hp_lag_bar != null:
		if _hp_lag_value > float(_last_hp):
			_hp_lag_value = maxf(float(_last_hp), _hp_lag_value - maxf(35.0, (_hp_lag_value - float(_last_hp)) * 3.8) * delta)
		else:
			_hp_lag_value = float(_last_hp)
		hp_lag_bar.value = _hp_lag_value
	_update_hp_color()
	if _skill_cd_rect == null or _skill_meta_label == null:
		return
	var unlocked: bool = &"right_arm" in GameState.restored_body_parts
	if not unlocked:
		_skill_cd_rect.visible = true
		_skill_cd_rect.color = Color(0.06, 0.04, 0.04, 0.62)
		return
	var ability: AbilityData = BodyPartManager.get_active_ability(&"right_arm")
	if ability == null:
		return
	var cd: float = BodyPartManager.get_ability_cooldown_remaining(ability.id)
	if cd > 0.0:
		_skill_cd_rect.visible = true
		_skill_cd_rect.color = Color(0.08, 0.06, 0.06, 0.58)
		_skill_meta_label.text = "[F] CD %.1fs" % cd
	else:
		_skill_cd_rect.visible = false
		var res_name: String = "Kegare" if ability.mode == AbilityData.ModeType.YOKAI else "Tenaga"
		_skill_meta_label.text = "[F] %d %s · [Tab] Mode" % [int(ability.cost), res_name]


## Membangun panel slot Skill bergaya tinta emas di pojok kiri bawah agar tidak mengganggu bar HP bos.
func _setup_skill_slot() -> void:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "SkillSlotPanel"
	panel.anchor_left = 0.0
	panel.anchor_top = 1.0
	panel.anchor_right = 0.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 26.0
	panel.offset_top = -104.0
	panel.offset_right = 310.0
	panel.offset_bottom = -20.0
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 0.84)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.84, 0.7, 0.42, 0.9)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_right = 8
	style.corner_radius_bottom_left = 8
	panel.add_theme_stylebox_override("panel", style)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)

	var icon_wrap: Control = Control.new()
	icon_wrap.custom_minimum_size = Vector2(64.0, 64.0)
	row.add_child(icon_wrap)

	_skill_icon = TextureRect.new()
	_skill_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	_skill_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_skill_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_wrap.add_child(_skill_icon)

	_skill_cd_rect = ColorRect.new()
	_skill_cd_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_skill_cd_rect.color = Color(0.06, 0.04, 0.04, 0.6)
	_skill_cd_rect.visible = false
	icon_wrap.add_child(_skill_cd_rect)

	var text_box: VBoxContainer = VBoxContainer.new()
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	text_box.add_theme_constant_override("separation", 2)
	row.add_child(text_box)

	_skill_name_label = Label.new()
	_skill_name_label.add_theme_font_size_override("font_size", 18)
	_skill_name_label.add_theme_color_override("font_color", Color(0.96, 0.9, 0.78, 1.0))
	text_box.add_child(_skill_name_label)

	_skill_meta_label = Label.new()
	_skill_meta_label.add_theme_font_size_override("font_size", 14)
	_skill_meta_label.add_theme_color_override("font_color", Color(0.84, 0.72, 0.5, 0.95))
	text_box.add_child(_skill_meta_label)

	add_child(panel)


## Memperbarui ikon dan label skill saat mode berubah atau Tangan Kanan pulih.
func _on_skill_status_changed(_arg: Variant = null, _arg2: Variant = null) -> void:
	_refresh_skill_slot()


## Menyesuaikan tampilan ikon Cakar Oni / Ofuda Segel sesuai mode efektif Tangan Kanan.
func _refresh_skill_slot() -> void:
	if _skill_icon == null or _skill_name_label == null or _skill_meta_label == null:
		return
	var eff_mode: StringName = BodyPartManager.get_effective_mode(&"right_arm")
	var unlocked: bool = &"right_arm" in GameState.restored_body_parts
	if eff_mode == &"yokai":
		_skill_icon.texture = TEX_ICON_CAKAR_ONI
		_skill_name_label.text = "Cakar Oni" if unlocked else "Cakar Oni (Terkunci)"
	else:
		_skill_icon.texture = TEX_ICON_OFUDA_SEGEL
		_skill_name_label.text = "Ofuda Segel" if unlocked else "Ofuda Segel (Terkunci)"
	if not unlocked:
		_skill_meta_label.text = "Kalahkan Bos 1 Oni · [Tab] Mode"


## Memperbarui bar HP angka dan teks saat HP pemain berubah.
func _on_health_changed(current_hp: int, max_hp: int) -> void:
	_last_hp = current_hp
	_last_max_hp = max_hp
	_refresh_hp_bar(current_hp, max_hp)


## Menyinkronkan nilai sapuan kuas HP, lag bar krem pudar, dan hierarki angka "100 / 100".
func _refresh_hp_bar(current_hp: int, max_hp: int) -> void:
	var safe_max: int = maxi(1, max_hp)
	var safe_cur: int = clampi(current_hp, 0, safe_max)
	if hp_bar != null:
		hp_bar.max_value = float(safe_max)
		hp_bar.value = float(safe_cur)
	if hp_lag_bar != null:
		hp_lag_bar.max_value = float(safe_max)
		if _hp_lag_value < float(safe_cur):
			_hp_lag_value = float(safe_cur)
		hp_lag_bar.value = _hp_lag_value
	if hp_current_label != null:
		hp_current_label.text = "%d" % safe_cur
	if hp_max_label != null:
		hp_max_label.text = "/ %d" % safe_max
	_update_hp_color()


## Menyesuaikan tint sapuan tinta HP: vermilion penuh (>50%), bara peringatan (25-50%), crimson berdenyut (<25%).
func _update_hp_color() -> void:
	if hp_bar == null:
		return
	var ratio: float = float(_last_hp) / float(maxi(1, _last_max_hp))
	if ratio <= 0.25:
		var pulse: float = 0.5 + 0.5 * sin(_hp_pulse_time * 9.0)
		hp_bar.tint_progress = Color(0.84, 0.42, 0.36, 1.0).lerp(Color(1.18, 0.72, 0.62, 1.0), pulse)
	elif ratio <= 0.5:
		hp_bar.tint_progress = Color(1.08, 0.76, 0.42, 1.0)
	else:
		hp_bar.tint_progress = Color.WHITE


## Memperbarui deretan ikon labu Hyotan saat jumlah isi berubah.
func _on_hyotan_changed(charges: int, max_charges: int) -> void:
	_last_hyotan = charges
	_last_max_hyotan = max_charges
	_rebuild_icons(hyotan_row, charges, max_charges, TEX_HYOTAN_FULL, TEX_HYOTAN_EMPTY, Vector2(22.0, 32.0))


## Memperbarui nilai progress bar Tenaga dan Kegare.
func _on_resources_changed(tenaga: float, kegare: float) -> void:
	if tenaga_bar != null:
		tenaga_bar.value = tenaga
	if kegare_bar != null:
		kegare_bar.value = kegare


## Menampilkan state aksi aktif secara ringkas agar tidak memenuhi langit layar.
func _on_state_changed(state_name: String) -> void:
	if state_label != null:
		state_label.text = "%s  |  A/D · Space · Shift · J · K · L Parry · F Jurus · Tab Mode" % state_name


## Membangun ulang barisan ikon penuh dan kosong pada wadah HUD.
func _rebuild_icons(
		container: HBoxContainer,
		current_count: int,
		max_count: int,
		full_tex: Texture2D,
		empty_tex: Texture2D,
		icon_size: Vector2
) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		child.queue_free()
	for i: int in range(maxi(0, max_count)):
		var icon: TextureRect = TextureRect.new()
		icon.custom_minimum_size = icon_size
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = full_tex if i < current_count else empty_tex
		container.add_child(icon)
