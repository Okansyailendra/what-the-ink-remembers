class_name IntroScene
extends Control
## Adegan perkenalan singkat sebelum pemain melangkah ke Desa Terbakar (Bab 1).

@onready var body_label: Label = $StoryMargin/StoryPanel/Margin/StoryVBox/BodyLabel
@onready var step_label: Label = $StoryMargin/StoryPanel/Margin/StoryVBox/FooterRow/StepLabel
@onready var next_button: Button = $StoryMargin/StoryPanel/Margin/StoryVBox/FooterRow/NextButton
@onready var illustration_rect: TextureRect = $Backdrop/IllustrationRect

const INTRO_BEATS: Array[String] = [
	"Kegelapan merembes lewat tinta yang mengering.\nKau terbangun di atas segel batu yang retak, tanpa nama dan tanpa ingatan.",
	"Tubuhmu bukan milikmu seutuhnya — jahitan wujud yokai gabungan terikat bersama\nbilahan katana tua dan topeng yang retak.",
	"Ramalan kuno menyebut sepuluh Penjaga. Hanya dengan menaklukkan mereka,\nsatu per satu bagian tubuh manusiamu—dan kebenaran yang terlupakan—akan kembali.\n\nKabut pegunungan menyambutmu di halaman gubuk tua Sōjirō."
]

var _beat_index: int = 0


## Menampilkan bait pembuka pertama dan memberi fokus ke tombol lanjut.
func _ready() -> void:
	_refresh_beat()
	if next_button != null:
		next_button.pressed.connect(_advance_or_start)
		next_button.grab_focus()


## Mendukung tombol Enter/Space atau interact untuk melanjutkan adegan perkenalan.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump") or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_advance_or_start()


## Maju ke bait teks berikutnya atau berpindah ke Gubuk Pegunungan Sōjirō saat selesai.
func _advance_or_start() -> void:
	_beat_index += 1
	if _beat_index >= INTRO_BEATS.size():
		SceneRouter.change_scene("res://scenes/world/mountain_hut_prologue.tscn")
		return
	_refresh_beat()


## Memperbarui isi teks narasi dan indikator langkah pada gulungan cerita.
func _refresh_beat() -> void:
	if body_label != null:
		body_label.text = INTRO_BEATS[_beat_index]
	if step_label != null:
		step_label.text = "%d / %d" % [_beat_index + 1, INTRO_BEATS.size()]
	if next_button != null:
		next_button.text = "Menuju Gubuk Sōjirō" if _beat_index == INTRO_BEATS.size() - 1 else "Lanjut"
	if illustration_rect != null:
		illustration_rect.modulate.a = 0.0
		var tween: Tween = create_tween()
		tween.tween_property(illustration_rect, "modulate:a", 0.92, 0.45)
