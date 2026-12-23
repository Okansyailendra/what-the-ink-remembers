extends Node
## Stub pengelola audio kosong; implementasi musik dan efek suara dikerjakan terpisah.


## Memainkan efek suara berdasarkan ID suara.
func play_sfx(_sound_id: StringName, _volume_db: float = 0.0) -> void:
	pass


## Memainkan musik latar dengan transisi pudar masuk.
func play_music(_track_id: StringName, _fade_sec: float = 0.5) -> void:
	pass


## Menghentikan musik latar dengan transisi pudar keluar.
func stop_music(_fade_sec: float = 0.5) -> void:
	pass
