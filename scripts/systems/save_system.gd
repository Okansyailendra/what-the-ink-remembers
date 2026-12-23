extends Node
## Stub sistem simpan dan muat data permainan berversi (3 slot).

const SAVE_FORMAT_VERSION: int = 1
const MAX_SLOTS: int = 3
const SAVE_DIR: String = "user://saves"


## Mengembalikan path file simpanan untuk nomor slot tertentu (1-3).
func get_save_path(slot_index: int) -> String:
	var clamped_slot: int = clampi(slot_index, 1, MAX_SLOTS)
	return "%s/slot_%d.json" % [SAVE_DIR, clamped_slot]


## Mengecek apakah slot simpanan sudah memiliki file data.
func has_save(slot_index: int) -> bool:
	return FileAccess.file_exists(get_save_path(slot_index))


## Stub penyimpanan slot (implementasi penuh pada tahap sistem Kuil dan Save).
func save_slot(_slot_index: int) -> bool:
	return false


## Stub pemuatan slot (implementasi penuh pada tahap sistem Kuil dan Save).
func load_slot(_slot_index: int) -> bool:
	return false
