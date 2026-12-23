class_name AttackPattern
extends Resource
## Data satu pola serangan bos yang dapat dipakai ulang dan disetel dari file .tres.

enum TelegraphType {
	RED,
	GOLD,
	INDIGO,
}

enum AttackKind {
	MELEE_SWING,
	CHARGE_DASH,
	SLAM_AOE,
	PROJECTILE,
	LEAP_SLAM,
}

@export var pattern_id: StringName = &"pattern"
@export var display_name: String = "Serangan Bos"
@export var attack_kind: AttackKind = AttackKind.MELEE_SWING
@export var telegraph_type: TelegraphType = TelegraphType.RED
@export_range(0.4, 0.8, 0.05) var telegraph_duration: float = 0.6

@export_group("Hitbox dan Damage")
@export var hitbox_size: Vector2 = Vector2(110.0, 90.0)
@export var hitbox_offset: Vector2 = Vector2(85.0, 0.0)
@export var damage: int = 16
@export var knockback: Vector2 = Vector2(320.0, -240.0)
@export var active_duration: float = 0.24
@export var recover_duration: float = 0.65

@export_group("Gerak dan Proyektil")
@export var move_speed: float = 680.0
@export var leap_velocity: Vector2 = Vector2(360.0, -720.0)
@export var projectile_speed: float = 520.0
@export var projectile_count: int = 1
@export var projectile_spread_deg: float = 12.0

@export_group("Pemilihan dan Mekanik")
@export var selection_weight: float = 1.0
@export var min_phase: int = 1
@export var max_phase: int = 3
@export var combo_chain_count: int = 1
@export var triggers_vulnerability_on_wall: bool = false
@export var opens_weakpoint_on_recover: bool = false
