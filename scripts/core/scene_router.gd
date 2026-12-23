extends Node
## Stub pengatur perpindahan antar scene dan titik kemunculan pemain.

var current_scene_path: String = ""
var pending_spawn_point: StringName = &""


## Menyimpan path scene awal saat autoload siap.
func _ready() -> void:
	var current_scene: Node = get_tree().current_scene
	if current_scene != null:
		current_scene_path = current_scene.scene_file_path


## Memindahkan tree ke scene tujuan dan mencatat spawn point berikutnya.
func change_scene(scene_path: String, spawn_point: StringName = &"") -> Error:
	pending_spawn_point = spawn_point
	current_scene_path = scene_path
	return get_tree().change_scene_to_file(scene_path)


## Memuat ulang scene yang sedang berjalan saat ini.
func reload_current_scene() -> Error:
	return get_tree().reload_current_scene()
