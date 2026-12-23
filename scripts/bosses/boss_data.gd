class_name BossData
extends Resource
## Data lengkap bos dan mini-boss: statistik, fase, kelemahan, syarat masuk, dan hadiah kemenangan.

enum WeaknessType {
	NONE,
	WALL_CRASH,
	GLOWING_WEAKPOINT,
	RECOVER_WINDOW,
}

@export var id: StringName = &"test_boss"
@export var display_name: String = "Bos Uji"
@export var region_name: String = "Arena Uji"
@export var max_hp: int = 300
@export var body_size: Vector2 = Vector2(84.0, 128.0)
@export var body_color: Color = Color(0.55, 0.24, 0.22, 1.0)

@export_group("Fase dan Pola")
@export var phases: Array[BossPhaseData] = []
@export var intro_duration: float = 0.9
@export var decision_delay: float = 0.35

@export_group("Kelemahan (Momen Terbuka)")
@export var weakness_type: WeaknessType = WeaknessType.WALL_CRASH
@export var weakness_stagger_duration: float = 2.6
@export var weakness_damage_multiplier: float = 1.75

@export_group("Hadiah Kemenangan")
@export var body_part_id: StringName = &""
@export var weapon_id: StringName = &""
@export var memory_id: StringName = &""
@export var letter_id: StringName = &""

@export_group("Syarat Masuk dan Mini-Boss")
@export var required_restored_parts: int = 0
@export var required_ability_flags: Array[StringName] = []
@export var is_mini_boss: bool = false
@export_range(0.05, 0.9, 0.05) var flee_hp_ratio: float = 0.3
