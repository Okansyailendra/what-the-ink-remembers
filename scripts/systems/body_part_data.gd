class_name BodyPartData
extends Resource
## Data satu bagian tubuh pahlawan yang dipulihkan dari bos (memuat dua jurus: Yokai dan Pahlawan).

@export var id: StringName = &""
@export var display_name: String = ""
@export var order_index: int = 1
@export var boss_id: StringName = &""
@export_range(1, 5, 1) var power_stars: int = 2
@export var yokai_ability: AbilityData
@export var hero_ability: AbilityData
@export var restored: bool = false
## Kosong = ikut mode global, "yokai" = dikunci Yokai, "hero" = dikunci Pahlawan.
@export var pinned_mode: StringName = &""
@export var sprite_yokai: Texture2D
@export var sprite_human: Texture2D
