class_name TitleScreen
extends Control
## Layar judul pembuka game dengan akses ke adegan perkenalan awal atau langsung Desa Terbakar.

@onready var start_button: Button = $MenuMargin/MenuPanel/Margin/MenuVBox/StartButton
@onready var stage_button: Button = $MenuMargin/MenuPanel/Margin/MenuVBox/StageButton
@onready var quit_button: Button = $MenuMargin/MenuPanel/Margin/MenuVBox/QuitButton


## Menghubungkan tombol menu dan memberi fokus awal agar bisa dinavigasi keyboard/gamepad.
func _ready() -> void:
	if start_button != null:
		start_button.pressed.connect(_on_start_pressed)
		start_button.grab_focus()
	if stage_button != null:
		stage_button.pressed.connect(_on_stage_pressed)
	if quit_button != null:
		quit_button.pressed.connect(_on_quit_pressed)


## Memulai permainan dari adegan perkenalan awal dengan progres baru.
func _on_start_pressed() -> void:
	GameState.reset_state()
	BodyPartManager.reset_all_parts()
	SceneRouter.change_scene("res://scenes/ui/intro_scene.tscn")


## Langsung menuju wilayah Desa Terbakar untuk uji cepat Bab 1.
func _on_stage_pressed() -> void:
	GameState.reset_state()
	BodyPartManager.reset_all_parts()
	SceneRouter.change_scene("res://scenes/world/desa_terbakar_stage.tscn")


## Menutup aplikasi game.
func _on_quit_pressed() -> void:
	get_tree().quit()
