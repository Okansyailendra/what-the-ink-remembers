class_name BossHealthBar
extends CanvasLayer
## Placeholder UI bar HP bos, indikator fase, dan pesan urutan hadiah kemenangan.

@onready var container: Control = $RootContainer
@onready var name_label: Label = $RootContainer/VBoxContainer/HeaderRow/BossNameLabel
@onready var phase_label: Label = $RootContainer/VBoxContainer/HeaderRow/PhaseLabel
@onready var hp_bar: TextureProgressBar = get_node_or_null("RootContainer/VBoxContainer/HPStack/HPBar") as TextureProgressBar
@onready var hp_lag_bar: TextureProgressBar = get_node_or_null("RootContainer/VBoxContainer/HPStack/HPLagBar") as TextureProgressBar
@onready var hp_value_label: Label = get_node_or_null("RootContainer/VBoxContainer/HPStack/HPValueLabel") as Label
@onready var reward_banner: Label = $RewardBannerLabel
@onready var story_panel: PanelContainer = get_node_or_null("StoryPanel") as PanelContainer
@onready var story_body_label: Label = get_node_or_null("StoryPanel/Margin/VBox/StoryText") as Label
@onready var close_story_button: Button = get_node_or_null("StoryPanel/Margin/VBox/Buttons/CloseButton") as Button
@onready var menu_button: Button = get_node_or_null("StoryPanel/Margin/VBox/Buttons/MenuButton") as Button

var _active_boss_id: StringName = &""
var _banner_timer: float = 0.0
var _story_open_lock: float = 0.0
var _target_hp: float = 1500.0
var _lag_hp: float = 1500.0


## Menyambungkan sinyal EventBus untuk menampilkan dan memperbarui status bos.
func _ready() -> void:
	if container != null:
		container.visible = false
	if reward_banner != null:
		reward_banner.visible = false
	if story_panel != null:
		story_panel.visible = false
	if close_story_button != null:
		close_story_button.pressed.connect(_on_close_story_pressed)
	if menu_button != null:
		menu_button.pressed.connect(_on_menu_pressed)
	EventBus.boss_encounter_started.connect(_on_encounter_started)
	EventBus.boss_health_changed.connect(_on_health_changed)
	EventBus.boss_phase_changed.connect(_on_phase_changed)
	EventBus.boss_reward_granted.connect(_on_reward_granted)
	EventBus.boss_fled.connect(_on_boss_fled)
	EventBus.boss_encounter_finished.connect(_on_encounter_finished)


## Menghitung mundur efek bar susulan HP bos, banner hadiah kemenangan, dan kunci gulungan cerita.
func _process(delta: float) -> void:
	if hp_lag_bar != null:
		if _lag_hp > _target_hp:
			_lag_hp = maxf(_target_hp, _lag_hp - maxf(90.0, (_lag_hp - _target_hp) * 3.5) * delta)
		else:
			_lag_hp = _target_hp
		hp_lag_bar.value = _lag_hp
	if _banner_timer > 0.0:
		_banner_timer = maxf(0.0, _banner_timer - delta)
		if _banner_timer <= 0.0 and reward_banner != null:
			reward_banner.visible = false
	if _story_open_lock > 0.0:
		_story_open_lock = maxf(0.0, _story_open_lock - delta)
		if _story_open_lock <= 0.0 and story_panel != null and story_panel.visible:
			if close_story_button != null:
				close_story_button.disabled = false
				close_story_button.grab_focus()
			if menu_button != null:
				menu_button.disabled = false


## Mengatur nama bos saat pertarungan dimulai.
func set_boss_title(title: String) -> void:
	if name_label != null:
		name_label.text = title


## Menampilkan bar HP saat encounter dimulai.
func _on_encounter_started(boss_id: StringName) -> void:
	_active_boss_id = boss_id
	if container != null:
		container.visible = true
	if phase_label != null:
		phase_label.text = "Fase I"


## Memperbarui nilai ProgressBar, bar susulan, dan teks angka HP bos.
func _on_health_changed(boss_id: StringName, current_hp: int, max_hp: int) -> void:
	if _active_boss_id != &"" and boss_id != _active_boss_id:
		return
	var safe_max: int = maxi(1, max_hp)
	var safe_cur: int = clampi(current_hp, 0, safe_max)
	_target_hp = float(safe_cur)
	if hp_bar != null:
		hp_bar.max_value = float(safe_max)
		hp_bar.value = _target_hp
	if hp_lag_bar != null:
		hp_lag_bar.max_value = float(safe_max)
		if _lag_hp < _target_hp:
			_lag_hp = _target_hp
		hp_lag_bar.value = _lag_hp
	if hp_value_label != null:
		hp_value_label.text = "%d / %d" % [safe_cur, safe_max]


## Memperbarui label fase aktif (I, II, atau III).
func _on_phase_changed(boss_id: StringName, phase_number: int) -> void:
	if _active_boss_id != &"" and boss_id != _active_boss_id:
		return
	if phase_label != null:
		var roman: String = "I" if phase_number <= 1 else ("II" if phase_number == 2 else "III")
		phase_label.text = "Fase %s" % roman


## Menampilkan ringkasan 5 urutan hadiah kemenangan dari BossData.
func _on_reward_granted(
		_boss_id: StringName,
		part_id: StringName,
		weapon_id: StringName,
		memory_id: StringName,
		letter_id: StringName
) -> void:
	if reward_banner == null:
		return
	reward_banner.text = "KEMENANGAN!\nPulih: %s | Senjata: %s\nIngatan: %s | Surat: %s | Flag Cerita: %d Bagian" % [
		String(part_id),
		String(weapon_id),
		String(memory_id),
		String(letter_id),
		GameState.restored_part_count,
	]
	reward_banner.visible = true
	_banner_timer = 5.0
	if _boss_id == &"boss_01_oni" or _active_boss_id == &"boss_01_oni":
		_show_oni_story_scroll()


## Menampilkan gulungan Ingatan 1, Surat Sayo 1, dan Kanabo Tempa setelah Bos 1 Oni dikalahkan.
func _show_oni_story_scroll() -> void:
	if story_panel == null:
		return
	if story_body_label != null:
		story_body_label.text = (
			"BAGIAN TUBUH PULIH: Tangan Kanan (Wujud Manusia Terbuka)\n"
			+ "SENJATA UNIK DIPEROLEH: Kanabo Tempa (Tanda Tempa Tetsuya)\n\n"
			+ "KEPINGAN INGATAN 1 — MASA KECIL DI DESA:\n"
			+ "\"Tawa tiga sahabat terdengar di tepi desa yang masih utuh—pandai besi muda, "
			+ "ksatria muda berpedang kayu, dan gadis yang menatap hangat di samping bengkel.\"\n\n"
			+ "SURAT SAYO 1:\n"
			+ "\"Hari ini kita berlarian lagi melewati gerbang kayu. "
			+ "Aku hanya berharap hari-hari tenang seperti ini tidak pernah berakhir.\""
		)
	story_panel.visible = true
	_story_open_lock = 0.65
	if close_story_button != null:
		close_story_button.disabled = true
	if menu_button != null:
		menu_button.disabled = true


## Menutup panel gulungan cerita agar pemain bisa lanjut menguji arena.
func _on_close_story_pressed() -> void:
	if _story_open_lock > 0.0:
		return
	if story_panel != null:
		story_panel.visible = false


## Kembali ke layar judul utama.
func _on_menu_pressed() -> void:
	if _story_open_lock > 0.0:
		return
	SceneRouter.change_scene("res://scenes/ui/title_screen.tscn")


## Menampilkan pemberitahuan ketika mini-boss kabur sebelum mati.
func _on_boss_fled(boss_id: StringName) -> void:
	if reward_banner == null:
		return
	reward_banner.text = "MINI-BOSS (%s) KABUR!" % String(boss_id)
	reward_banner.visible = true
	_banner_timer = 3.5


## Menyembunyikan bar HP setelah bos dikalahkan atau kabur.
func _on_encounter_finished(boss_id: StringName) -> void:
	if boss_id != _active_boss_id:
		return
	if container != null:
		container.visible = false
	_active_boss_id = &""
