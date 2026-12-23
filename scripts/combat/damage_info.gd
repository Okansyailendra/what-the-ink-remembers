class_name DamageInfo
extends Resource
## Struktur data untuk membawa informasi serangan antar Hitbox dan Hurtbox.

enum AttackType {
	NORMAL,
	HEAVY,
	RED,
	GOLD,
	INDIGO,
}

@export var amount: int = 10
@export var attack_type: AttackType = AttackType.NORMAL
@export var knockback: Vector2 = Vector2.ZERO
@export var can_parry: bool = false
@export var unblockable: bool = false
@export var stagger_duration: float = 0.0
@export var hit_stop_duration: float = 0.07
@export var is_pogo_attack: bool = false
@export var weapon_kind: StringName = &"blade"
@export var impact_weight: float = 1.0

# Referensi node sumber serangan diisi saat runtime, tidak di-export ke .tres.
var source: Node = null


## Membuat salinan DamageInfo secara ringkas untuk setiap serangan aktif.
static func create(
		p_amount: int,
		p_type: AttackType,
		p_source: Node,
		p_knockback: Vector2 = Vector2.ZERO,
		p_can_parry: bool = false,
		p_unblockable: bool = false,
		p_stagger: float = 0.0,
		p_hit_stop: float = 0.07,
		p_is_pogo: bool = false,
		p_weapon_kind: StringName = &"blade",
		p_impact_weight: float = 1.0
) -> DamageInfo:
	var info: DamageInfo = DamageInfo.new()
	info.amount = p_amount
	info.attack_type = p_type
	info.source = p_source
	info.knockback = p_knockback
	info.can_parry = p_can_parry
	info.unblockable = p_unblockable
	info.stagger_duration = p_stagger
	info.hit_stop_duration = p_hit_stop
	info.is_pogo_attack = p_is_pogo
	info.weapon_kind = p_weapon_kind
	info.impact_weight = p_impact_weight
	return info
