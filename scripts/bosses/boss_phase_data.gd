class_name BossPhaseData
extends Resource
## Konfigurasi pola serangan dan modifikasi arena untuk satu fase pertarungan bos.

@export_range(1, 3, 1) var phase_number: int = 1
@export_range(0.0, 1.0, 0.01) var hp_threshold_ratio: float = 1.0
@export var patterns: Array[AttackPattern] = []
@export var speed_multiplier: float = 1.0
@export var recover_multiplier: float = 1.0
@export var transition_duration: float = 0.9

@export_group("Modifikasi Arena")
@export var arena_modifier_tag: StringName = &""
@export var enable_arena_hazards: bool = false
@export var spawn_extra_pillars: bool = false
