class_name BodyPartPanel
extends CanvasLayer
## Panel P3 untuk memantau mode Yokai/Pahlawan, ambang Kegare, pin Kuil, dan tombol uji bagian tubuh.

@onready var status_label: Label = $TopRightBox/StatusLabel
@onready var toggle_button: Button = $TopRightBox/ToggleButton
@onready var panel: PanelContainer = $DrawerPanel
@onready var summary_label: Label = $DrawerPanel/Margin/VBox/SummaryLabel
@onready var parts_list: VBoxContainer = $DrawerPanel/Margin/VBox/Scroll/PartsList
@onready var switch_mode_button: Button = $DrawerPanel/Margin/VBox/DebugRow/SwitchModeButton
@onready var kegare_55_button: Button = $DrawerPanel/Margin/VBox/DebugRow/Kegare55Button
@onready var kegare_85_button: Button = $DrawerPanel/Margin/VBox/DebugRow/Kegare85Button
@onready var kegare_100_button: Button = $DrawerPanel/Margin/VBox/DebugRow/Kegare100Button
@onready var restore_all_button: Button = $DrawerPanel/Margin/VBox/DebugRow/RestoreAllButton
@onready var close_button: Button = $DrawerPanel/Margin/VBox/Header/CloseButton

var _player_resources: PlayerResources = null
var _last_kegare: float = 0.0


## Menyambungkan sinyal BodyPartManager, EventBus, dan seluruh tombol uji P3.
func _ready() -> void:
	if panel != null:
		panel.visible = false
	if toggle_button != null:
		toggle_button.pressed.connect(_toggle_panel)
	if close_button != null:
		close_button.pressed.connect(_toggle_panel)
	if switch_mode_button != null:
		switch_mode_button.pressed.connect(func() -> void: BodyPartManager.try_switch_mode())
	if kegare_55_button != null:
		kegare_55_button.pressed.connect(func() -> void: _set_player_kegare(55.0))
	if kegare_85_button != null:
		kegare_85_button.pressed.connect(func() -> void: _set_player_kegare(85.0))
	if kegare_100_button != null:
		kegare_100_button.pressed.connect(func() -> void: _set_player_kegare(100.0))
	if restore_all_button != null:
		restore_all_button.pressed.connect(_restore_all_parts)

	BodyPartManager.part_restored.connect(func(_id: StringName, _p: BodyPartData) -> void: _refresh_ui())
	BodyPartManager.mode_switched.connect(func(_y: bool) -> void: _refresh_ui())
	BodyPartManager.part_pin_changed.connect(func(_id: StringName, _m: StringName) -> void: _refresh_ui())
	BodyPartManager.body_parts_loaded.connect(func(_c: int) -> void: _refresh_ui())
	EventBus.player_resources_changed.connect(_on_resources_changed)
	_refresh_ui()


## Mengizinkan tombol menu atau F1 untuk membuka/menutup panel bagian tubuh.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		_toggle_panel()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).keycode == KEY_F1:
			_toggle_panel()


## Membuka atau menutup panel daftar bagian tubuh dan debug Kegare.
func _toggle_panel() -> void:
	if panel == null:
		return
	panel.visible = not panel.visible
	if panel.visible:
		_refresh_ui()


## Memperbarui status mode global dan ambang Kegare di pojok kanan atas.
func _on_resources_changed(_tenaga: float, kegare: float) -> void:
	_last_kegare = kegare
	_refresh_header_status()


## Memperbarui teks status ringkas dan cooldown ganti mode.
func _refresh_header_status() -> void:
	if status_label == null:
		return
	var mode_text: String = "YOKAI" if BodyPartManager.is_yokai_mode else "PAHLAWAN"
	var tier: String = _get_tier_text()
	status_label.text = "Mode: %s  |  Kegare: %.0f [%s]  |  Bagian: %d/%d" % [
		mode_text,
		_last_kegare,
		tier,
		BodyPartManager.restored_count,
		BodyPartManager.get_all_parts().size(),
	]


## Membangun ulang daftar baris setiap BodyPartData secara dinamis dari BodyPartManager.
func _refresh_ui() -> void:
	_refresh_header_status()
	if summary_label != null:
		var flags: Array[String] = []
		for f: StringName in [&"can_wall_cling", &"can_glide", &"can_fly", &"can_double_dash", &"can_break_walls"]:
			if BodyPartManager.has_movement_flag(f):
				flags.append(String(f))
		summary_label.text = "Flag Gerak Aktif: %s" % (", ".join(flags) if not flags.is_empty() else "Belum ada")

	if parts_list == null:
		return
	for child: Node in parts_list.get_children():
		child.queue_free()

	for part: BodyPartData in BodyPartManager.get_all_parts():
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var active_ab: AbilityData = BodyPartManager.get_active_ability(part.id)
		var ab_text: String = "Terkunci"
		if part.restored and active_ab != null:
			ab_text = "%s (%.0f %s)" % [
				active_ab.display_name,
				active_ab.cost,
				"K" if active_ab.resource_type == AbilityData.ResourceType.KEGARE else ("T" if active_ab.resource_type == AbilityData.ResourceType.TENAGA else "-"),
			]

		var info: Label = Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_font_size_override("font_size", 15)
		info.text = "%d. %s (%d★) — %s" % [part.order_index, part.display_name, part.power_stars, ab_text]
		row.add_child(info)

		var pid: StringName = part.id
		if not part.restored:
			var rbtn: Button = Button.new()
			rbtn.text = "Pulihkan"
			rbtn.pressed.connect(func() -> void: BodyPartManager.restore_part(pid))
			row.add_child(rbtn)
		else:
			var opt: OptionButton = OptionButton.new()
			opt.add_item("Global", 0)
			opt.add_item("Pin Yokai", 1)
			opt.add_item("Pin Pahlawan", 2)
			if part.pinned_mode == &"yokai":
				opt.selected = 1
			elif part.pinned_mode == &"hero":
				opt.selected = 2
			else:
				opt.selected = 0
			opt.item_selected.connect(func(idx: int) -> void:
				var m: StringName = &""
				if idx == 1:
					m = &"yokai"
				elif idx == 2:
					m = &"hero"
				BodyPartManager.set_pinned_mode(pid, m)
			)
			row.add_child(opt)
		parts_list.add_child(row)


## Mengubah nilai Kegare pemain aktif untuk menguji 4 ambang termasuk Amuk.
func _set_player_kegare(val: float) -> void:
	if _player_resources == null:
		var p: Node = get_tree().get_first_node_in_group("player")
		if p != null:
			_player_resources = p.get_node_or_null("PlayerResources") as PlayerResources
	if _player_resources != null:
		_player_resources.set_kegare(val)
	_refresh_header_status()


## Memulihkan seluruh bagian tubuh yang terdaftar untuk uji cepat.
func _restore_all_parts() -> void:
	for part: BodyPartData in BodyPartManager.get_all_parts():
		BodyPartManager.restore_part(part.id)
	_refresh_ui()


## Membaca nama ambang Kegare terbaru langsung dari PlayerResources bila tersedia.
func _get_tier_text() -> String:
	if _player_resources == null:
		var p: Node = get_tree().get_first_node_in_group("player")
		if p != null:
			_player_resources = p.get_node_or_null("PlayerResources") as PlayerResources
	if _player_resources != null:
		return _player_resources.get_kegare_tier_name()
	if _last_kegare >= 80.0:
		return "LUAP"
	if _last_kegare >= 50.0:
		return "GELISAH"
	return "NORMAL"
