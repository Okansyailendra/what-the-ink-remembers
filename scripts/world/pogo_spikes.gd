class_name PogoSpikes
extends Node2D
## Duri lantai greybox untuk menguji pogo di duri sekaligus hazard damage -1 Ruas.

@onready var hazard_hitbox: HitboxComponent = $HazardHitbox
var _hazard_info: DamageInfo


## Menyalakan hitbox duri secara aktif selama berada di arena.
func _ready() -> void:
	_hazard_info = DamageInfo.create(
		1,
		DamageInfo.AttackType.NORMAL,
		self,
		Vector2(0.0, -340.0),
		false,
		true,
		0.0,
		0.05,
		false
	)
	if hazard_hitbox != null:
		hazard_hitbox.activate(_hazard_info)
