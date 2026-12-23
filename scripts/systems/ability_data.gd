class_name AbilityData
extends Resource
## Data satu kemampuan aktif atau pasif dari bagian tubuh (mode Yokai atau Pahlawan).

enum ModeType {
	YOKAI,
	HERO,
}

enum ResourceType {
	NONE,
	KEGARE,
	TENAGA,
}

@export var id: StringName = &""
@export var display_name: String = ""
@export var mode: ModeType = ModeType.HERO
@export var resource_type: ResourceType = ResourceType.TENAGA
@export var cost: float = 0.0
@export var cooldown: float = 0.0
@export var damage: int = 0
@export var duration: float = 0.0
@export_multiline var description: String = ""
@export var effect_tags: Array[StringName] = []
@export var grants_movement: Array[StringName] = []
