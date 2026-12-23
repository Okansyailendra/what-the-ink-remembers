class_name DebugHUD
extends CanvasLayer
## Overlay debug P2 untuk memantau HP (Ruas Tinta), Hyotan, Tenaga, Kegare, dan state Player.

@onready var hp_label: Label = $Panel/MarginContainer/VBoxContainer/HPLabel
@onready var hyotan_label: Label = $Panel/MarginContainer/VBoxContainer/HyotanLabel
@onready var tenaga_label: Label = $Panel/MarginContainer/VBoxContainer/TenagaLabel
@onready var kegare_label: Label = $Panel/MarginContainer/VBoxContainer/KegareLabel
@onready var state_label: Label = $Panel/MarginContainer/VBoxContainer/StateLabel
@onready var controls_label: Label = $Panel/MarginContainer/VBoxContainer/ControlsLabel


## Menyambungkan sinyal dari EventBus agar UI debug selalu terbarui tanpa polling tiap frame.
func _ready() -> void:
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.player_resources_changed.connect(_on_resources_changed)
	EventBus.player_hyotan_changed.connect(_on_hyotan_changed)
	EventBus.player_state_changed.connect(_on_state_changed)

	if controls_label != null:
		controls_label.text = "A/D: Lari | Space/Z: Lompat | Shift/C: Dash (Cancel) | J/X: Kombo | S+J: Pogo | Tahan K: Heavy | L/Q: Parry | H: Hyotan"


## Memperbarui tampilan Ruas Tinta (HP).
func _on_health_changed(current_hp: int, max_hp: int) -> void:
	if hp_label != null:
		hp_label.text = "Ruas Tinta (HP): %d / %d" % [current_hp, max_hp]


## Memperbarui tampilan Tenaga dan Kegare.
func _on_resources_changed(tenaga: float, kegare: float) -> void:
	if tenaga_label != null:
		tenaga_label.text = "Tenaga: %.0f / 99" % tenaga
	if kegare_label != null:
		kegare_label.text = "Kegare: %.0f / 100" % kegare


## Memperbarui tampilan jumlah isi Hyotan.
func _on_hyotan_changed(charges: int, max_charges: int) -> void:
	if hyotan_label != null:
		hyotan_label.text = "Hyotan: %d / %d" % [charges, max_charges]


## Memperbarui tampilan state Player saat ini.
func _on_state_changed(state_name: String) -> void:
	if state_label != null:
		state_label.text = "State: %s" % state_name
