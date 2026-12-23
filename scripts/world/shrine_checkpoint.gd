class_name ShrineCheckpoint
extends Area2D
## Kuil checkpoint di dekat arena: memulihkan HP/Hyotan, menyimpan respawn, dan mereset arena uji.

signal shrine_activated(shrine_id: StringName)

@export var shrine_id: StringName = &"shrine_test_boss"

@onready var prompt_label: Label = $PromptLabel
@onready var visual_rect: ColorRect = get_node_or_null("Visual") as ColorRect
@onready var visual_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D

var _player_inside: Player = null


## Menghubungkan deteksi area pemain dan menyembunyikan teks petunjuk interaksi.
func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if prompt_label != null:
		prompt_label.visible = false


## Mengecek tombol interact saat Player berdiri di dekat kuil.
func _physics_process(_delta: float) -> void:
	if _player_inside == null:
		return
	if Input.is_action_just_pressed("interact"):
		_activate_shrine()


## Menandai titik respawn, memulihkan Player, dan memancarkan sinyal reset arena uji.
func _activate_shrine() -> void:
	GameState.current_shrine_id = shrine_id
	if _player_inside != null:
		_player_inside.restore_at_checkpoint(global_position + Vector2(0.0, -36.0))
	if visual_rect != null:
		visual_rect.color = Color(0.95, 0.78, 0.25, 1.0)
	if visual_sprite != null:
		visual_sprite.modulate = Color(1.2, 1.1, 0.75, 1.0)
	if prompt_label != null:
		prompt_label.text = "Kuil Aktif! (HP & Hyotan Penuh)"
	shrine_activated.emit(shrine_id)


## Menampilkan petunjuk interaksi ketika Player mendekati kuil.
func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_inside = body as Player
		if prompt_label != null:
			prompt_label.text = "Tekan [E] Istirahat Kuil · [F1] Pin Mode"
			prompt_label.visible = true


## Menyembunyikan petunjuk saat Player menjauh dari kuil.
func _on_body_exited(body: Node2D) -> void:
	if body == _player_inside:
		_player_inside = null
		if prompt_label != null:
			prompt_label.visible = false
