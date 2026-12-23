class_name MountainHutPrologue
extends Node2D
## Prolog di Gubuk Pegunungan Sōjirō: atmosfer gunung, lore stele, prop Edo, foreshadowing Sōjirō, sasaran udara, reward Hyōtan, dan transisi Bab I.

const DESA_TERBAKAR_SCENE: String = "res://scenes/world/desa_terbakar_stage.tscn"
const STORY_LINES_INTRO: Array[String] = [
	"SŌJIRŌ\n\"Akhirnya kau terbangun juga. Tubuhmu itu jahitan sepuluh yokai—napasmu berat, dan namamu lenyap bersama segel yang retak.\"",
	"SŌJIRŌ\n\"Ramalan kuno menyebut Sepuluh Penjaga. Jika kau ingin kembali menjadi manusia, taklukkan mereka dan rebut lagi tiap bagian tubuhmu.\"",
	"SŌJIRŌ\n\"Coba gerakmu pada boneka jerami dulu [J & tahan K]. Setelah tanganmu panas, temui aku [E] untuk latih tanding sungguhan.\"",
]
const STORY_LINES_STELE: Array[String] = [
	"PRASASTI TUA (SEKIHI)\n\"Tatkala bulan tinta retak, sepuluh jiwa dikurung untuk menyegel gerbang—bukan hanya monster, namun juga dosa para penjaga.\"",
	"PRASASTI TUA (SEKIHI)\n\"Di kaki timur gunung ini pernah berdiri desa tenang berbau pinus. Jangan percaya mata yang terlalu tenang di dekat api.\"",
]
const STORY_LINE_READY_SPAR: String = "SŌJIRŌ\n\"Cukup lumayan. Sekarang hadapi aku! Tangkis kilau EMAS dengan [L], hindari ayunan MERAH dengan [Shift]—kita uji kemampuanmu!\""
const STORY_LINE_TRAINING_DONE: String = "SŌJIRŌ\n\"Ha... langkahmu mulai tajam. Ambillah jimat ini sebagai bekal. Ikuti gerbang torii ke kanan... Desa Terbakar menunggumu.\""
const STORY_LINES_CHAT: Array[String] = [
	"SŌJIRŌ\n\"Tinta yang tumpah tak pernah kembali ke botolnya. Jaga amarahmu di desa nanti—Kegare menyukai tangan yang terburu-buru.\"",
	"SŌJIRŌ\n\"Tangkisan yang tepat bukan soal kekuatan, melainkan menunggu napas lawan kosong sesaat sebelum menebas.\"",
	"SŌJIRŌ\n\"Kalau ingin mengasah gerak lagi sebelum turun gunung, aku selalu siap latih tanding.\"",
]

const PATH_TORII_ART: String = "res://assets/art/environments/mountain_hut/torii_gate_shimenawa.png"
const PATH_STELE_ART: String = "res://assets/art/environments/mountain_hut/mountain_lore_stele.png"
const PATH_BOKKEN_ART: String = "res://assets/art/environments/mountain_hut/bokken_rack.png"
const PATH_JIZO_ART: String = "res://assets/art/environments/mountain_hut/jizo_statue.png"
const PATH_PLATFORM_SUPPORT_ART: String = "res://assets/art/environments/mountain_hut/platform_wood_supports.png"
const PATH_TARGET_STAND_ART: String = "res://assets/art/environments/mountain_hut/aerial_target_stand.png"
const PATH_TARGET_DISC_ART: String = "res://assets/art/environments/mountain_hut/aerial_target_disc.png"

@export var floor_surface_y: float = 816.0

@onready var player: Player = $Player
@onready var dummy: TrainingDummy = $TrainingDummy
@onready var sojiro: SojiroSparring = $SojiroNPC
@onready var sojiro_area: Area2D = $SojiroNPC/InteractArea
@onready var sojiro_prompt: Label = $SojiroNPC/PromptLabel
@onready var boss_bar: BossHealthBar = $BossHealthBar
@onready var exit_area: Area2D = $ExitGate/InteractArea
@onready var exit_prompt: Label = $ExitGate/PromptLabel
@onready var dialog_root: Control = $PrologueUI/DialogRoot
@onready var dialog_label: Label = $PrologueUI/DialogRoot/DialogMargin/DialogText
@onready var dialog_hint: Label = $PrologueUI/DialogRoot/DialogMargin/DialogHint
@onready var checklist_label: Label = $PrologueUI/ChecklistLabel

var _near_sojiro: bool = false
var _near_exit: bool = false
var _near_stele: bool = false
var _dialog_open: bool = false
var _dialog_lines: Array[String] = []
var _dialog_index: int = 0
var _start_sparring_after_dialog: bool = false
var _foreshadow_after_dialog: bool = false
var _choice_open: bool = false
var _choice_panel: PanelContainer = null
var _chat_index: int = 0
var _intro_talked: bool = false
var _hut_exit_playing: bool = false
var _transition_playing: bool = false

var _step_move_jump: bool = false
var _step_light_combo: bool = false
var _step_heavy_attack: bool = false
var _step_parry: bool = false
var _step_dodge: bool = false
var _step_duel_won: bool = false
var _step_aerial_target: bool = false
var _saw_move: bool = false
var _saw_jump: bool = false
var _light_hits_on_dummy: int = 0
var _ready_prompted: bool = false

var _mist_sprites: Array[Sprite2D] = []
var _lantern_halo: Sprite2D = null
var _distant_glow: Sprite2D = null
var _distant_smoke: CPUParticles2D = null
var _stele_prompt: Label = null
var _dummy_key_hint: Label = null
var _sojiro_key_hint: Label = null
var _target_pivot: Node2D = null
var _target_disc_sprite: Sprite2D = null
var _target_key_hint: Label = null
var _reward_banner: Label = null
var _time_sec: float = 0.0
var _edo_font: SystemFont = null


## Menyiapkan interaksi Sōjirō, properti gunung, atmosfer, sasaran udara, hint tombol, dan animasi keluar gubuk.
func _ready() -> void:
	_edo_font = SystemFont.new()
	_edo_font.font_names = PackedStringArray(["Liberation Serif", "FreeSerif", "Noto Serif", "Georgia", "serif"])
	_edo_font.font_weight = 700

	if sojiro_area != null:
		sojiro_area.body_entered.connect(_on_sojiro_body_entered)
		sojiro_area.body_exited.connect(_on_sojiro_body_exited)
	if exit_area != null:
		exit_area.body_entered.connect(_on_exit_body_entered)
		exit_area.body_exited.connect(_on_exit_body_exited)
	if sojiro_prompt != null:
		sojiro_prompt.visible = false
	if exit_prompt != null:
		exit_prompt.visible = false
	if dialog_root != null:
		dialog_root.visible = false
	if boss_bar != null:
		boss_bar.set_boss_title("Sōjirō — Latih Tanding")

	_connect_tutorial_signals()
	_try_load_hut_art()
	_build_torii_gate_art()
	_build_hut_props()
	_build_lore_stele()
	_build_platform_supports()
	_build_aerial_target()
	_build_diegetic_hints()
	_build_reward_banner()
	_build_mentor_choice_ui()
	_spawn_mountain_atmosphere()
	_refresh_checklist()
	_play_hut_exit_cutscene()


## Menggerakkan kabut gunung, denyut lentera, asap desa di kejauhan, dan hint tombol mengambang.
func _process(delta: float) -> void:
	_time_sec += delta
	for i: int in range(_mist_sprites.size()):
		var ms: Sprite2D = _mist_sprites[i]
		if is_instance_valid(ms):
			ms.position.x += (14.0 + float(i) * 8.0) * delta
			if ms.position.x > 2580.0:
				ms.position.x = -380.0

	if is_instance_valid(_lantern_halo):
		var pulse: float = 0.96 + 0.08 * sin(_time_sec * 3.1) + 0.03 * sin(_time_sec * 7.4)
		_lantern_halo.scale = Vector2(pulse, pulse)
		_lantern_halo.modulate.a = 0.85 + 0.15 * sin(_time_sec * 2.7)

	# Asap & semburat merah kejauhan di kanan menguat pelan saat mendekati gerbang torii
	if player != null:
		var prox: float = clampf((player.global_position.x - 950.0) / 980.0, 0.25, 1.0)
		if is_instance_valid(_distant_glow):
			_distant_glow.modulate.a = prox * (0.48 + 0.08 * sin(_time_sec * 1.9))
		if is_instance_valid(_distant_smoke):
			_distant_smoke.modulate.a = 0.35 + 0.5 * prox

		if is_instance_valid(_dummy_key_hint) and dummy != null:
			var show_dummy_hint: bool = (
				dummy.visible
				and not _is_dummy_basics_done()
				and not _dialog_open
				and absf(player.global_position.x - dummy.global_position.x) < 210.0
			)
			_dummy_key_hint.visible = show_dummy_hint
			if show_dummy_hint:
				_dummy_key_hint.position = Vector2(-115.0, -158.0 + sin(_time_sec * 4.0) * 3.5)

		if is_instance_valid(_target_key_hint) and is_instance_valid(_target_pivot):
			var show_target_hint: bool = (
				not _step_aerial_target
				and not _dialog_open
				and (sojiro == null or not sojiro.sparring_active)
				and absf(player.global_position.x - _target_pivot.global_position.x) < 230.0
			)
			_target_key_hint.visible = show_target_hint
			if show_target_hint:
				_target_key_hint.position = Vector2(-68.0, -158.0 + sin(_time_sec * 4.2) * 3.0)


## Menghubungkan deteksi otomatis latihan boneka pasif, sparring Sōjirō, telegraf tombol, dan pengaman HP.
func _connect_tutorial_signals() -> void:
	EventBus.player_state_changed.connect(_on_player_state_changed)
	EventBus.player_health_changed.connect(_on_player_health_changed)
	if dummy != null and dummy.hurtbox != null:
		dummy.hurtbox.damage_received.connect(_on_dummy_damaged)
	if sojiro != null:
		sojiro.parry_practiced.connect(_on_sojiro_parry_practiced)
		sojiro.dodge_practiced.connect(_on_sojiro_dodge_practiced)
		sojiro.sparring_completed.connect(_on_sojiro_sparring_completed)
		sojiro.attack_telegraphed.connect(_on_sojiro_attack_telegraphed)


## Memastikan pemain tidak gugur saat berlatih tanding bersama mentor (HP ditahan aman di 15).
func _on_player_health_changed(current_hp: int, _max_hp: int) -> void:
	if sojiro != null and sojiro.sparring_active and current_hp > 0 and current_hp < 15:
		if player != null and player.health != null:
			player.health.heal(15 - current_hp)


## Memutar adegan pembuka singkat: karakter melangkah keluar dari pintu shoji gubuk Sōjirō ke batu pijakan.
func _play_hut_exit_cutscene() -> void:
	if player == null or not ResourceLoader.exists("res://assets/art/environments/mountain_hut/mountain_hut.png"):
		_open_dialog(STORY_LINES_INTRO)
		_intro_talked = true
		return

	_hut_exit_playing = true
	player.set_physics_process(false)
	var door_start: Vector2 = Vector2(489.0, 744.0)
	var step_land: Vector2 = Vector2(566.0, 774.0)
	player.global_position = door_start
	player.visual_root.scale = Vector2(0.72, 0.72)
	player.visual_root.modulate = Color(0.72, 0.56, 0.42, 0.0)

	var anim: AnimatedSprite2D = player.get_node_or_null("VisualRoot/PlayerAnim") as AnimatedSprite2D
	if anim != null and anim.sprite_frames != null and anim.sprite_frames.has_animation(&"run"):
		anim.play(&"run")
		anim.speed_scale = 0.72

	var tw: Tween = create_tween()
	tw.tween_interval(0.18)
	tw.tween_property(player.visual_root, "modulate", Color(0.86, 0.74, 0.62, 1.0), 0.35)
	tw.parallel().tween_property(player, "global_position", Vector2(528.0, 758.0), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(player.visual_root, "scale", Vector2(0.88, 0.88), 0.55)
	tw.tween_property(player, "global_position", step_land, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(player.visual_root, "scale", Vector2.ONE, 0.48)
	tw.parallel().tween_property(player.visual_root, "modulate", Color.WHITE, 0.48)
	tw.tween_callback(func() -> void:
		if anim != null and anim.sprite_frames != null and anim.sprite_frames.has_animation(&"idle"):
			anim.speed_scale = 1.0
			anim.play(&"idle")
		player.set_physics_process(true)
		_hut_exit_playing = false
		_open_dialog(STORY_LINES_INTRO)
		_intro_talked = true
	)


## Menangani input [E] untuk lanjut dialog, membaca prasasti lore, memulai latih tanding, atau transisi ke Desa Terbakar.
func _unhandled_input(event: InputEvent) -> void:
	if _hut_exit_playing or _transition_playing:
		return
	if _choice_open:
		if event is InputEventKey and event.pressed and not event.echo:
			var kc: Key = (event as InputEventKey).keycode
			if kc == KEY_1:
				_on_choice_talk()
				get_viewport().set_input_as_handled()
			elif kc == KEY_2:
				_on_choice_rematch()
				get_viewport().set_input_as_handled()
			elif kc == KEY_ESCAPE:
				_close_mentor_choice()
				get_viewport().set_input_as_handled()
		return
	if _dialog_open:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
			_advance_dialog()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact"):
		if _near_exit:
			_play_chapter_transition_to_desa()
			get_viewport().set_input_as_handled()
		elif _near_stele and (sojiro == null or not sojiro.sparring_active):
			_open_dialog(STORY_LINES_STELE)
			get_viewport().set_input_as_handled()
		elif _near_sojiro and sojiro != null and not sojiro.sparring_active:
			if _step_duel_won:
				_open_mentor_choice()
			else:
				_start_sparring_after_dialog = true
				_open_dialog([STORY_LINE_READY_SPAR])
			get_viewport().set_input_as_handled()


## Membuka gulungan dialog di tengah bawah layar.
func _open_dialog(lines: Array[String]) -> void:
	if dialog_root == null or dialog_label == null or lines.is_empty():
		return
	_dialog_lines = lines.duplicate()
	_dialog_index = 0
	_dialog_open = true
	if sojiro != null and lines[0].begins_with("SŌJIRŌ"):
		sojiro.set_talking(true)
	dialog_root.visible = true
	dialog_label.text = _dialog_lines[0]
	if dialog_hint != null:
		dialog_hint.text = "[E / Space] %s (%d/%d)" % [
			"Mulai Latih Tanding" if _start_sparring_after_dialog and _dialog_lines.size() == 1 else "Lanjut",
			1,
			_dialog_lines.size(),
		]


## Memajukan baris dialog aktif, memicu sparring atau foreshadowing mata amber bila dijadwalkan.
func _advance_dialog() -> void:
	_dialog_index += 1
	if _dialog_index >= _dialog_lines.size():
		_dialog_open = false
		if dialog_root != null:
			dialog_root.visible = false
		if sojiro != null:
			sojiro.set_talking(false)
		if _foreshadow_after_dialog and sojiro != null:
			_foreshadow_after_dialog = false
			sojiro.play_amber_eye_glint()
		if _start_sparring_after_dialog and sojiro != null:
			_start_sparring_after_dialog = false
			if sojiro_prompt != null:
				sojiro_prompt.visible = false
			if dummy != null:
				dummy.visible = false
				if dummy.hurtbox != null:
					dummy.hurtbox.is_invincible = true
			sojiro.start_sparring()
		return
	if dialog_label != null:
		dialog_label.text = _dialog_lines[_dialog_index]
	if dialog_hint != null:
		dialog_hint.text = "[E / Space] %s (%d/%d)" % [
			"Tutup" if _dialog_index == _dialog_lines.size() - 1 else "Lanjut",
			_dialog_index + 1,
			_dialog_lines.size(),
		]


## Memainkan transisi tinta hitam dengan judul bab sebelum masuk Desa Terbakar.
func _play_chapter_transition_to_desa() -> void:
	if _transition_playing:
		return
	_transition_playing = true
	if sojiro != null and sojiro.sparring_active:
		sojiro.stop_sparring()
	if player != null:
		player.set_physics_process(false)

	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "ChapterTransitionLayer"
	layer.layer = 50
	add_child(layer)

	var veil: ColorRect = ColorRect.new()
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.05, 0.04, 0.04, 0.0)
	layer.add_child(veil)

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -460.0
	box.offset_right = 460.0
	box.offset_top = -70.0
	box.offset_bottom = 70.0
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.modulate.a = 0.0
	box.add_theme_constant_override("separation", 10)
	layer.add_child(box)

	var title: Label = Label.new()
	title.text = "Bab I — Desa Terbakar"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", _edo_font)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.96, 0.89, 0.72, 1.0))
	title.add_theme_color_override("font_outline_color", Color(0.18, 0.06, 0.04, 0.9))
	title.add_theme_constant_override("outline_size", 4)
	box.add_child(title)

	var sub: Label = Label.new()
	sub.text = "Jejak abu di ujung jalan gunung..."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_override("font", _edo_font)
	sub.add_theme_font_size_override("font_size", 21)
	sub.add_theme_color_override("font_color", Color(0.84, 0.56, 0.42, 0.92))
	box.add_child(sub)

	var tw: Tween = create_tween()
	tw.tween_property(veil, "color:a", 1.0, 0.58).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(box, "modulate:a", 1.0, 0.48)
	tw.tween_interval(1.15)
	tw.tween_callback(func() -> void:
		SceneRouter.change_scene(DESA_TERBAKAR_SCENE)
	)


## Mendeteksi langkah gerak & lompat dari perubahan state pemain.
func _on_player_state_changed(state_name: String) -> void:
	if state_name.begins_with("RUN"):
		_saw_move = true
	elif state_name.begins_with("JUMP"):
		_saw_jump = true
	if _saw_move and _saw_jump and not _step_move_jump:
		_step_move_jump = true
		_refresh_checklist()


## Mendeteksi keberhasilan kombo ringan & Heavy Attack pada boneka jerami pasif.
func _on_dummy_damaged(damage_info: DamageInfo) -> void:
	if damage_info == null:
		return
	if damage_info.attack_type == DamageInfo.AttackType.HEAVY:
		if not _step_heavy_attack:
			_step_heavy_attack = true
			_refresh_checklist()
	else:
		_light_hits_on_dummy += 1
		if _light_hits_on_dummy >= 3 and not _step_light_combo:
			_step_light_combo = true
			_refresh_checklist()

	if _is_dummy_basics_done() and not _ready_prompted and _intro_talked and not _step_duel_won:
		_ready_prompted = true
		if sojiro_prompt != null and _near_sojiro:
			sojiro_prompt.text = "[E] Mulai Latih Tanding"


## Menampilkan hint tombol mengambang di atas Sōjirō saat kilau emas/merah muncul sebelum pemain berhasil.
func _on_sojiro_attack_telegraphed(is_gold: bool) -> void:
	if not is_instance_valid(_sojiro_key_hint):
		return
	if is_gold and _step_parry:
		return
	if not is_gold and _step_dodge:
		return
	_sojiro_key_hint.text = "[L] PARRY!" if is_gold else "[Shift] DASH!"
	_sojiro_key_hint.add_theme_color_override(
		"font_color",
		Color(1.0, 0.9, 0.36, 1.0) if is_gold else Color(1.0, 0.42, 0.32, 1.0)
	)
	_sojiro_key_hint.visible = true
	_sojiro_key_hint.modulate.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_interval(0.58)
	tw.tween_property(_sojiro_key_hint, "modulate:a", 0.0, 0.28)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_sojiro_key_hint):
			_sojiro_key_hint.visible = false
	)


## Menandai langkah Parry berhasil saat menangkis serangan emas Sōjirō.
func _on_sojiro_parry_practiced() -> void:
	if is_instance_valid(_sojiro_key_hint):
		_sojiro_key_hint.visible = false
	if not _step_parry:
		_step_parry = true
		_refresh_checklist()


## Menandai langkah menghindar berhasil saat dash melewati tebasan merah Sōjirō.
func _on_sojiro_dodge_practiced() -> void:
	if is_instance_valid(_sojiro_key_hint):
		_sojiro_key_hint.visible = false
	if not _step_dodge:
		_step_dodge = true
		_refresh_checklist()


## Menutup sesi latih tanding, memberi bonus +1 Hyōtan + pulih HP penuh + foreshadowing mata amber Sōjirō.
func _on_sojiro_sparring_completed() -> void:
	var first_win: bool = not _step_duel_won
	_step_duel_won = true
	if player != null and player.health != null:
		player.health.reset_health()
	if player != null and player.resources != null:
		if first_win:
			player.resources.grant_bonus_hyotan(1)
		else:
			player.resources.refill_hyotan()
	if dummy != null:
		dummy.visible = true
		if dummy.hurtbox != null:
			dummy.hurtbox.is_invincible = false
	if is_instance_valid(_sojiro_key_hint):
		_sojiro_key_hint.visible = false
	if sojiro != null:
		VfxSpawner.spawn_ofuda_cast_seal(self, sojiro.global_position + Vector2(0.0, -76.0))
		sojiro.play_amber_eye_glint()
	if first_win:
		_show_reward_banner("Jimat Sōjirō: +1 Hyōtan · HP Pulih Penuh")
		_foreshadow_after_dialog = true
	else:
		_show_reward_banner("Latih Tanding Selesai · HP Pulih Penuh")
	_refresh_checklist()
	_open_dialog([STORY_LINE_TRAINING_DONE if first_win else "SŌJIRŌ\n\"Bagus, gerakanmu makin tajam. Mau istirahat, bicara, atau latih tanding lagi?\""])


## Membuat panel pilihan bersih [1] Bicara / [2] Latih Tanding Ulang sesudah menang pertama.
func _build_mentor_choice_ui() -> void:
	var ui: CanvasLayer = get_node_or_null("PrologueUI") as CanvasLayer
	if ui == null:
		return
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "MentorChoicePanel"
	panel.visible = false
	panel.anchor_left = 0.34
	panel.anchor_right = 0.66
	panel.anchor_top = 0.72
	panel.anchor_bottom = 0.86
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.07, 0.06, 0.9)
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.76, 0.62, 0.38, 0.9)
	panel.add_theme_stylebox_override("panel", style)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var heading: Label = Label.new()
	heading.text = "Sōjirō — Pilih Interaksi"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font", _edo_font)
	heading.add_theme_font_size_override("font_size", 18)
	heading.add_theme_color_override("font_color", Color(0.96, 0.89, 0.72, 1.0))
	vb.add_child(heading)

	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	vb.add_child(row)

	var btn_talk: Button = Button.new()
	btn_talk.text = "[1] Bicara"
	btn_talk.custom_minimum_size = Vector2(150.0, 38.0)
	btn_talk.add_theme_font_override("font", _edo_font)
	btn_talk.pressed.connect(_on_choice_talk)
	row.add_child(btn_talk)

	var btn_spar: Button = Button.new()
	btn_spar.text = "[2] Latih Tanding Ulang"
	btn_spar.custom_minimum_size = Vector2(210.0, 38.0)
	btn_spar.add_theme_font_override("font", _edo_font)
	btn_spar.pressed.connect(_on_choice_rematch)
	row.add_child(btn_spar)

	ui.add_child(panel)
	_choice_panel = panel


## Membuka pilihan bicara atau latih tanding ulang dengan Sōjirō.
func _open_mentor_choice() -> void:
	if not is_instance_valid(_choice_panel):
		return
	_choice_open = true
	if sojiro != null:
		sojiro.set_talking(true)
	if sojiro_prompt != null:
		sojiro_prompt.visible = false
	_choice_panel.visible = true


## Menutup panel pilihan Sōjirō.
func _close_mentor_choice() -> void:
	_choice_open = false
	if is_instance_valid(_choice_panel):
		_choice_panel.visible = false
	if sojiro != null:
		sojiro.set_talking(false)


## Menjalankan opsi [1] Bicara santai (tanpa memicu bayangan atau kilatan berulang).
func _on_choice_talk() -> void:
	_close_mentor_choice()
	var line: String = STORY_LINES_CHAT[_chat_index % STORY_LINES_CHAT.size()]
	_chat_index += 1
	_open_dialog([line])


## Menjalankan opsi [2] Latih Tanding Ulang melawan Sōjirō sepuasnya.
func _on_choice_rematch() -> void:
	_close_mentor_choice()
	_start_sparring_after_dialog = true
	_open_dialog(["SŌJIRŌ\n\"Oh? Masih ingin berlatih? Baiklah—tangkis emas [L], hindari merah [Shift]. Ayo!\""])


## Memperlihatkan banner kecil hadiah emas setelah menyelesaikan latih tanding.
func _show_reward_banner(msg: String) -> void:
	if not is_instance_valid(_reward_banner):
		return
	_reward_banner.text = msg
	_reward_banner.visible = true
	_reward_banner.modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(_reward_banner, "modulate:a", 1.0, 0.32)
	tw.tween_interval(2.6)
	tw.tween_property(_reward_banner, "modulate:a", 0.0, 0.65)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_reward_banner):
			_reward_banner.visible = false
	)


## Mengecek apakah latihan dasar boneka jerami sudah selesai.
func _is_dummy_basics_done() -> bool:
	return _step_move_jump and _step_light_combo and _step_heavy_attack


## Memperbarui checklist latihan ringkas di kanan atas.
func _refresh_checklist() -> void:
	if checklist_label == null:
		return
	var lines: Array[String] = [
		"Latihan Sōjirō",
		"%s Gerak & Lompat [A/D · Space]" % ("[✓]" if _step_move_jump else "[ ]"),
		"%s Kombo 3× Boneka [J]" % ("[✓]" if _step_light_combo else "[ ]"),
		"%s Heavy Attack [Tahan K]" % ("[✓]" if _step_heavy_attack else "[ ]"),
		"%s Parry Emas Sōjirō [L]" % ("[✓]" if _step_parry else "[ ]"),
		"%s Dash Merah Sōjirō [Shift]" % ("[✓]" if _step_dodge else "[ ]"),
		"%s Menangi Latih Tanding [E Sōjirō]" % ("[✓]" if _step_duel_won else "[ ]"),
		"%s Sasaran Udara [Opsional]" % ("[✓]" if _step_aerial_target else "[ ]"),
	]
	if _step_duel_won:
		lines.append("→ Jalan ke gerbang torii kanan [E]")
	checklist_label.text = "\n".join(lines)


## Memuat gambar gubuk kayu pegunungan ke sprite properti.
func _try_load_hut_art() -> void:
	var hut_path: String = "res://assets/art/environments/mountain_hut/mountain_hut.png"
	if ResourceLoader.exists(hut_path):
		var hut_spr: Sprite2D = get_node_or_null("MountainHutProp/ArtSprite") as Sprite2D
		if hut_spr != null:
			hut_spr.texture = load(hut_path) as Texture2D
			hut_spr.scale = Vector2(0.76, 0.76)
			hut_spr.position = Vector2(0.0, -305.5 * 0.76)
			hut_spr.visible = true
			var ph: Node2D = get_node_or_null("MountainHutProp/Placeholder") as Node2D
			if ph != null:
				ph.visible = false


## Mengganti placeholder balok torii kanan dengan sprite gerbang torii usang + tali shimenawa.
func _build_torii_gate_art() -> void:
	var gate: Node2D = get_node_or_null("ExitGate") as Node2D
	if gate == null or not ResourceLoader.exists(PATH_TORII_ART):
		return
	for n: String in ["GateLeft", "GateRight", "GateTop", "GateSub"]:
		var rect: CanvasItem = gate.get_node_or_null(n) as CanvasItem
		if rect != null:
			rect.visible = false
	var spr: Sprite2D = Sprite2D.new()
	spr.name = "ToriiArtSprite"
	spr.texture = load(PATH_TORII_ART) as Texture2D
	spr.scale = Vector2(0.76, 0.76)
	# Torii HD 530x460 (sedikit ditanam di garis tanah belakang)
	spr.position = Vector2(0.0, -222.0 * 0.76 - 4.0)
	spr.modulate = Color(0.95, 0.91, 0.84, 0.99)
	spr.z_index = 0
	gate.add_child(spr)
	VfxSpawner.add_ground_shadow(gate, 260.0, -2.0)
	var sign_lbl: Label = gate.get_node_or_null("SignLabel") as Label
	if sign_lbl != null:
		sign_lbl.offset_top = -364.0
		sign_lbl.offset_bottom = -338.0
	if exit_prompt != null:
		exit_prompt.offset_top = -392.0
		exit_prompt.offset_bottom = -366.0


## Menempatkan rak bokken kayu di samping gubuk dan patung Jizō tertanam di belakang bibir jalan kanan.
func _build_hut_props() -> void:
	if ResourceLoader.exists(PATH_BOKKEN_ART):
		var rack: Node2D = Node2D.new()
		rack.name = "BokkenRackProp"
		# Di atas beranda kayu kering (engawa) tepat di bawah atap & lentera gubuk — kaki kayu utuh menapak papan!
		rack.position = Vector2(630.0, 774.0)
		rack.z_index = -1
		var rspr: Sprite2D = Sprite2D.new()
		rspr.texture = load(PATH_BOKKEN_ART) as Texture2D
		rspr.scale = Vector2(0.33, 0.33)
		rspr.position = Vector2(0.0, -87.0 * 0.33)
		rspr.modulate = Color(0.95, 0.9, 0.8, 0.99)
		rack.add_child(rspr)
		VfxSpawner.add_ground_shadow(rack, 88.0, -1.0)
		add_child(rack)

	if ResourceLoader.exists(PATH_JIZO_ART):
		var jizo: Node2D = Node2D.new()
		jizo.name = "JizoStatueProp"
		# ditanam tepat di belakang bibir rumput GroundTile di sisi luar kanan torii
		jizo.position = Vector2(2152.0, 796.0)
		jizo.z_index = -1
		var jspr: Sprite2D = Sprite2D.new()
		jspr.texture = load(PATH_JIZO_ART) as Texture2D
		jspr.scale = Vector2(0.46, 0.46)
		jspr.position = Vector2(0.0, -94.0 * 0.46)
		jspr.modulate = Color(0.95, 0.91, 0.84, 0.98)
		jizo.add_child(jspr)
		VfxSpawner.add_ground_shadow(jizo, 64.0, 0.0)
		add_child(jizo)


## Membuat batu prasasti lore opsional [E] Baca tertanam alami di belakang bibir jalan batu (Ground).
func _build_lore_stele() -> void:
	if not ResourceLoader.exists(PATH_STELE_ART):
		return
	var stele: Node2D = Node2D.new()
	stele.name = "LoreStele"
	# Ground opaque top di x=1665 ada di y=789 -> alas prasasti di y=797 terbenam ~8px di balik rumput tanah!
	stele.position = Vector2(1665.0, 797.0)
	stele.z_index = -1
	add_child(stele)

	var spr: Sprite2D = Sprite2D.new()
	spr.texture = load(PATH_STELE_ART) as Texture2D
	spr.scale = Vector2(0.48, 0.48)
	spr.position = Vector2(0.0, -118.0 * 0.48)
	spr.modulate = Color(0.98, 0.94, 0.86, 0.97)
	stele.add_child(spr)
	VfxSpawner.add_ground_shadow(stele, 94.0, -6.0)

	var area: Area2D = Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var col: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(96.0, 120.0)
	col.shape = rect
	col.position = Vector2(0.0, -56.0)
	area.add_child(col)
	area.body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			_near_stele = true
			if is_instance_valid(_stele_prompt):
				_stele_prompt.visible = true
	)
	area.body_exited.connect(func(body: Node2D) -> void:
		if body is Player:
			_near_stele = false
			if is_instance_valid(_stele_prompt):
				_stele_prompt.visible = false
	)
	stele.add_child(area)

	var prompt: Label = Label.new()
	prompt.text = "[E] Baca Prasasti"
	prompt.visible = false
	prompt.offset_left = -80.0
	prompt.offset_right = 80.0
	prompt.offset_top = -142.0
	prompt.offset_bottom = -118.0
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_override("font", _edo_font)
	prompt.add_theme_font_size_override("font_size", 14)
	prompt.add_theme_color_override("font_color", Color(0.98, 0.9, 0.64, 1.0))
	prompt.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.04, 0.96))
	prompt.add_theme_constant_override("outline_size", 4)
	stele.add_child(prompt)
	_stele_prompt = prompt


## Memasang struktur tiang kayu bertiang silang & alas batu sumi-e di bawah LowRockPlatform.
func _build_platform_supports() -> void:
	var plat: Node2D = get_node_or_null("LowRockPlatform") as Node2D
	if plat == null or not ResourceLoader.exists(PATH_PLATFORM_SUPPORT_ART):
		return
	for n: String in ["PostL", "PostR"]:
		var r: CanvasItem = plat.get_node_or_null(n) as CanvasItem
		if r != null:
			r.visible = false
	var sup: Sprite2D = Sprite2D.new()
	sup.name = "WoodSupportsArt"
	sup.texture = load(PATH_PLATFORM_SUPPORT_ART) as Texture2D
	# Tinggi gambar 104: bagian atas tepat di bawah papan bridge (y lokal +4), bawah di jalan batu (y lokal +90)
	sup.scale = Vector2(0.84, 0.88)
	sup.position = Vector2(0.0, 48.0)
	sup.z_index = -1
	plat.add_child(sup)
	plat.move_child(sup, 0)


## Memasang sasaran gantung latihan lompatan: tiang diam kokoh + cakram bandul berayun tepat di ujung tali.
func _build_aerial_target() -> void:
	var plat: Node2D = get_node_or_null("LowRockPlatform") as Node2D
	if plat == null or not ResourceLoader.exists(PATH_TARGET_STAND_ART) or not ResourceLoader.exists(PATH_TARGET_DISC_ART):
		return
	var target: Node2D = Node2D.new()
	target.name = "AerialTarget"
	# Permukaan atas LowRockPlatform berada di y lokal -12
	target.position = Vector2(18.0, -12.0)
	plat.add_child(target)

	var sc: float = 0.68
	var stand: Sprite2D = Sprite2D.new()
	stand.name = "TargetStand"
	stand.texture = load(PATH_TARGET_STAND_ART) as Texture2D
	stand.scale = Vector2(sc, sc)
	# Alas kayu gambar berada di y=205 dari 210 (center=105 -> offset=-100)
	stand.position = Vector2(0.0, -100.0 * sc)
	target.add_child(stand)

	# Simpul tali di atas lengan kayu (160x210): px=(104, 26) -> relatif center=(+24, -79)
	var pivot: Node2D = Node2D.new()
	pivot.name = "TargetPivot"
	pivot.position = Vector2(24.0 * sc, -100.0 * sc - 79.0 * sc)
	target.add_child(pivot)
	_target_pivot = pivot

	var disc: Sprite2D = Sprite2D.new()
	disc.name = "TargetDisc"
	disc.texture = load(PATH_TARGET_DISC_ART) as Texture2D
	disc.scale = Vector2(sc, sc)
	# Pivot gambar disc (100x130) berada di (50, 5) -> offset=(0, +60)
	disc.position = Vector2(0.0, 60.0 * sc)
	pivot.add_child(disc)
	_target_disc_sprite = disc

	var hurt: HurtboxComponent = HurtboxComponent.new()
	hurt.collision_layer = 32
	hurt.collision_mask = 0
	var col: CollisionShape2D = CollisionShape2D.new()
	var circ: CircleShape2D = CircleShape2D.new()
	circ.radius = 28.0
	col.shape = circ
	# Pusat bullseye relatif pivot: y=(81 - 5) = 76
	col.position = Vector2(0.0, 76.0 * sc)
	hurt.add_child(col)
	hurt.damage_received.connect(_on_aerial_target_hit)
	pivot.add_child(hurt)

	var hint: Label = Label.new()
	hint.name = "TargetKeyHint"
	hint.text = "[Lompat + J]"
	hint.visible = false
	hint.offset_left = -68.0
	hint.offset_right = 68.0
	hint.offset_top = -158.0
	hint.offset_bottom = -134.0
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_override("font", _edo_font)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(1.0, 0.92, 0.66, 0.96))
	hint.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.04, 0.96))
	hint.add_theme_constant_override("outline_size", 4)
	target.add_child(hint)
	_target_key_hint = hint


## Menangani pukulan pemain ke cakram gantung (hanya cakram & tali berayun, tanpa angka 0).
func _on_aerial_target_hit(_info: DamageInfo) -> void:
	if is_instance_valid(_target_pivot):
		var hit_pos: Vector2 = _target_pivot.global_position + Vector2(0.0, 52.0)
		var swing_dir: float = 1.0
		if player != null and player.global_position.x > hit_pos.x:
			swing_dir = -1.0
		var tw: Tween = create_tween()
		tw.tween_property(_target_pivot, "rotation", swing_dir * 0.52, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_target_pivot, "rotation", -swing_dir * 0.3, 0.16).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_target_pivot, "rotation", swing_dir * 0.14, 0.16).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_target_pivot, "rotation", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
		if is_instance_valid(_target_disc_sprite):
			_target_disc_sprite.modulate = Color(1.38, 1.18, 0.82, 1.0)
			tw.parallel().tween_property(_target_disc_sprite, "modulate", Color.WHITE, 0.32)
		VfxSpawner.spawn_hit_burst(self, hit_pos, Color(0.96, 0.78, 0.38, 0.95), 10)
		_spawn_word_pop(hit_pos + Vector2(0.0, -34.0), "TEPAT!", Color(1.0, 0.92, 0.56, 1.0))
	if not _step_aerial_target:
		_step_aerial_target = true
		if is_instance_valid(_target_key_hint):
			_target_key_hint.visible = false
		_refresh_checklist()
		if player != null and player.resources != null:
			player.resources.tenaga = minf(99.0, player.resources.tenaga + 25.0)
			EventBus.player_resources_changed.emit(player.resources.tenaga, player.resources.kegare)
		_show_reward_banner("Sasaran Udara Tepat! +25 Tenaga")


## Memunculkan teks pendek mengambang di dunia (seperti "TEPAT!") tanpa angka damage nol.
func _spawn_word_pop(world_pos: Vector2, word: String, color: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = word
	lbl.global_position = world_pos + Vector2(-48.0, -14.0)
	lbl.size = Vector2(96.0, 28.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 20
	lbl.add_theme_font_override("font", _edo_font)
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.03, 0.96))
	lbl.add_theme_constant_override("outline_size", 5)
	add_child(lbl)
	var tw: Tween = create_tween()
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y - 34.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.55).set_delay(0.14)
	tw.tween_callback(func() -> void:
		if is_instance_valid(lbl):
			lbl.queue_free()
	)


## Membuat label tombol kontekstual mengambang untuk boneka jerami dan telegraf Sōjirō.
func _build_diegetic_hints() -> void:
	if dummy != null:
		var dh: Label = Label.new()
		dh.name = "DummyKeyHint"
		dh.text = "[J] Kombo  ·  [Tahan K] Berat"
		dh.visible = false
		dh.offset_left = -115.0
		dh.offset_right = 115.0
		dh.offset_top = -158.0
		dh.offset_bottom = -134.0
		dh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dh.add_theme_font_override("font", _edo_font)
		dh.add_theme_font_size_override("font_size", 13)
		dh.add_theme_color_override("font_color", Color(1.0, 0.94, 0.72, 0.96))
		dh.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.04, 0.96))
		dh.add_theme_constant_override("outline_size", 4)
		dummy.add_child(dh)
		_dummy_key_hint = dh

	if sojiro != null:
		var sh: Label = Label.new()
		sh.name = "SojiroKeyHint"
		sh.visible = false
		sh.offset_left = -95.0
		sh.offset_right = 95.0
		sh.offset_top = -222.0
		sh.offset_bottom = -194.0
		sh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sh.add_theme_font_override("font", _edo_font)
		sh.add_theme_font_size_override("font_size", 18)
		sh.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.03, 0.98))
		sh.add_theme_constant_override("outline_size", 5)
		sojiro.add_child(sh)
		_sojiro_key_hint = sh


## Membuat banner hadiah emas ringkas di atas layar (dipakai untuk bonus Hyōtan / sasaran udara).
func _build_reward_banner() -> void:
	var ui: CanvasLayer = get_node_or_null("PrologueUI") as CanvasLayer
	if ui == null:
		return
	var lbl: Label = Label.new()
	lbl.name = "RewardBanner"
	lbl.visible = false
	lbl.anchors_preset = Control.PRESET_TOP_WIDE
	lbl.anchor_left = 0.25
	lbl.anchor_right = 0.75
	lbl.offset_top = 86.0
	lbl.offset_bottom = 128.0
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", _edo_font)
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.62, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03, 0.98))
	lbl.add_theme_constant_override("outline_size", 5)
	ui.add_child(lbl)
	_reward_banner = lbl


## Menambahkan kabut gunung melintas, daun gugur, cahaya lentera gubuk berdenyut, dan asap Desa Terbakar di kanan.
func _spawn_mountain_atmosphere() -> void:
	# 1. Kabut tipis melintas lembut di lembah gunung
	var mgrad: Gradient = Gradient.new()
	mgrad.set_color(0, Color(0.96, 0.92, 0.84, 0.0))
	mgrad.add_point(0.5, Color(0.96, 0.92, 0.84, 0.22))
	mgrad.set_color(mgrad.get_point_count() - 1, Color(0.96, 0.92, 0.84, 0.0))
	var mtex: GradientTexture2D = GradientTexture2D.new()
	mtex.width = 420
	mtex.height = 96
	mtex.fill = GradientTexture2D.FILL_RADIAL
	mtex.fill_from = Vector2(0.5, 0.5)
	mtex.fill_to = Vector2(1.0, 0.5)
	mtex.gradient = mgrad

	for idx: int in range(3):
		var ms: Sprite2D = Sprite2D.new()
		ms.name = "ValleyMist_%d" % idx
		ms.texture = mtex
		ms.position = Vector2(360.0 + float(idx) * 760.0, 620.0 + float(idx % 2) * 58.0)
		ms.scale = Vector2(2.1 + float(idx) * 0.25, 1.15)
		ms.z_index = -2
		add_child(ms)
		_mist_sprites.append(ms)

	# 2. Daun gugur / kelopak lembut melayang (tekstur bulat lembut, bukan kotak)
	var lgrad: Gradient = Gradient.new()
	lgrad.set_color(0, Color(0.92, 0.68, 0.44, 0.92))
	lgrad.add_point(0.6, Color(0.76, 0.46, 0.28, 0.7))
	lgrad.set_color(lgrad.get_point_count() - 1, Color(0.65, 0.36, 0.22, 0.0))
	var ltex: GradientTexture2D = GradientTexture2D.new()
	ltex.width = 24
	ltex.height = 16
	ltex.fill = GradientTexture2D.FILL_RADIAL
	ltex.fill_from = Vector2(0.5, 0.5)
	ltex.fill_to = Vector2(1.0, 0.5)
	ltex.gradient = lgrad

	var leaves: CPUParticles2D = CPUParticles2D.new()
	leaves.name = "DriftingLeaves"
	leaves.texture = ltex
	leaves.position = Vector2(1100.0, 240.0)
	leaves.amount = 28
	leaves.lifetime = 8.5
	leaves.preprocess = 3.5
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(1200.0, 120.0)
	leaves.direction = Vector2(-0.65, 0.72)
	leaves.spread = 32.0
	leaves.initial_velocity_min = 24.0
	leaves.initial_velocity_max = 62.0
	leaves.gravity = Vector2(-14.0, 15.0)
	leaves.angular_velocity_min = -55.0
	leaves.angular_velocity_max = 55.0
	leaves.scale_amount_min = 0.45
	leaves.scale_amount_max = 0.9
	leaves.color = Color(1.0, 1.0, 1.0, 0.78)
	leaves.z_index = -1
	add_child(leaves)

	# 3. Cahaya lentera hangat berdenyut pelan di bawah atap gubuk
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.8, 0.44, 0.42))
	grad.set_color(1, Color(1.0, 0.66, 0.28, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 240
	tex.height = 240
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.gradient = grad
	var halo: Sprite2D = Sprite2D.new()
	halo.name = "HutLanternHalo"
	halo.texture = tex
	halo.position = Vector2(565.0, 677.0)
	halo.z_index = -1
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = mat
	add_child(halo)
	_lantern_halo = halo

	# 4. Semburat merah & kepulan asap hitam jauh di langit timur (Desa Terbakar)
	var ggrad: Gradient = Gradient.new()
	ggrad.set_color(0, Color(0.82, 0.24, 0.14, 0.52))
	ggrad.add_point(0.5, Color(0.62, 0.2, 0.12, 0.22))
	ggrad.set_color(ggrad.get_point_count() - 1, Color(0.4, 0.12, 0.08, 0.0))
	var gtex: GradientTexture2D = GradientTexture2D.new()
	gtex.width = 360
	gtex.height = 360
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)
	gtex.gradient = ggrad
	var dglow: Sprite2D = Sprite2D.new()
	dglow.name = "DistantVillageFireGlow"
	dglow.texture = gtex
	dglow.position = Vector2(2150.0, 650.0)
	dglow.scale = Vector2(2.0, 1.45)
	dglow.z_index = -2
	dglow.modulate.a = 0.2
	add_child(dglow)
	_distant_glow = dglow

	var sgrad: Gradient = Gradient.new()
	sgrad.set_color(0, Color(0.16, 0.12, 0.11, 0.46))
	sgrad.add_point(0.55, Color(0.2, 0.15, 0.13, 0.22))
	sgrad.set_color(sgrad.get_point_count() - 1, Color(0.18, 0.14, 0.12, 0.0))
	var stex: GradientTexture2D = GradientTexture2D.new()
	stex.width = 128
	stex.height = 128
	stex.fill = GradientTexture2D.FILL_RADIAL
	stex.fill_from = Vector2(0.5, 0.5)
	stex.fill_to = Vector2(1.0, 0.5)
	stex.gradient = sgrad

	var smoke: CPUParticles2D = CPUParticles2D.new()
	smoke.name = "DistantVillageSmoke"
	smoke.texture = stex
	smoke.position = Vector2(2110.0, 740.0)
	smoke.amount = 22
	smoke.lifetime = 6.8
	smoke.preprocess = 3.5
	smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	smoke.emission_rect_extents = Vector2(95.0, 22.0)
	smoke.direction = Vector2(-0.22, -1.0)
	smoke.spread = 18.0
	smoke.initial_velocity_min = 36.0
	smoke.initial_velocity_max = 66.0
	smoke.gravity = Vector2(-10.0, -4.0)
	smoke.scale_amount_min = 0.85
	smoke.scale_amount_max = 1.95
	smoke.color = Color(1.0, 1.0, 1.0, 0.72)
	smoke.z_index = -2
	add_child(smoke)
	_distant_smoke = smoke


## Menampilkan petunjuk bicara / latih tanding saat mendekati Sōjirō dan menghentikan jalan santainya.
func _on_sojiro_body_entered(body: Node2D) -> void:
	if body is Player:
		_near_sojiro = true
		if sojiro != null:
			sojiro.set_player_nearby(true)
		if sojiro_prompt != null and sojiro != null and not sojiro.sparring_active:
			sojiro_prompt.text = "[E] Bicara / Latih Ulang" if _step_duel_won else "[E] Latih Tanding dengan Sōjirō"
			sojiro_prompt.visible = true


## Menyembunyikan petunjuk saat menjauh dan membiarkan Sōjirō lanjut berjalan santai.
func _on_sojiro_body_exited(body: Node2D) -> void:
	if body is Player:
		_near_sojiro = false
		if sojiro != null:
			sojiro.set_player_nearby(false)
		if _choice_open:
			_close_mentor_choice()
		if sojiro_prompt != null:
			sojiro_prompt.visible = false


## Menampilkan petunjuk gerbang menuju Desa Terbakar.
func _on_exit_body_entered(body: Node2D) -> void:
	if body is Player:
		_near_exit = true
		if exit_prompt != null:
			exit_prompt.visible = true
			exit_prompt.text = "[E] Turun ke Desa Terbakar" if _step_duel_won else "[E] Lewati Latihan → Desa Terbakar"


## Menyembunyikan petunjuk gerbang saat menjauh.
func _on_exit_body_exited(body: Node2D) -> void:
	if body is Player:
		_near_exit = false
		if exit_prompt != null:
			exit_prompt.visible = false
