class_name PlayerConfig
extends Resource
## Konfigurasi seluruh parameter gerak, tempur, HP, dan resource Player.

@export_group("Gerak Dasar")
@export var move_speed: float = 380.0
@export var ground_acceleration: float = 2800.0
@export var ground_friction: float = 3200.0
@export var air_acceleration: float = 2100.0
@export var air_friction: float = 1200.0
@export var gravity: float = 1550.0
@export var fall_gravity_multiplier: float = 1.35
@export var max_fall_speed: float = 980.0

@export_group("Lompat dan Toleransi")
@export var jump_velocity: float = -620.0
@export var jump_cut_multiplier: float = 0.45
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.12

@export_group("Dash")
@export var dash_speed: float = 820.0
@export var dash_duration: float = 0.16
@export var dash_iframe_duration: float = 0.25
@export var dash_cooldown: float = 0.6

@export_group("Kemampuan Terkunci")
@export var can_wall_cling: bool = false
@export var wall_slide_speed: float = 140.0
@export var wall_jump_velocity: Vector2 = Vector2(420.0, -580.0)
@export var can_glide: bool = false
@export var glide_max_fall_speed: float = 120.0
@export var can_fly: bool = false
@export var fly_speed: float = 320.0

@export_group("Tempur")
@export var light_combo_damages: Array[int] = [18, 18, 28]
@export var light_attack_duration: float = 0.35
@export var combo_reset_window: float = 0.65
@export var combo_forward_impulse: float = 160.0
@export var heavy_charge_time: float = 0.45
@export var heavy_auto_release_delay: float = 0.14
@export var heavy_attack_damage: int = 45
@export var heavy_attack_duration: float = 0.60
@export var heavy_stagger_duration: float = 0.9
@export var air_attack_damage: int = 16
@export var pogo_bounce_velocity: float = -540.0
@export var attack_knockback_x: float = 240.0
@export var heavy_knockback_x: float = 410.0
@export var hit_stop_duration: float = 0.045
@export var screen_shake_intensity: float = 2.8
@export var screen_shake_duration: float = 0.10

@export_group("Tempo Animasi Samurai")
@export var light_windup_durations: Array[float] = [0.09, 0.08, 0.14]
@export var light_active_durations: Array[float] = [0.11, 0.11, 0.14]
@export var light_recover_durations: Array[float] = [0.15, 0.14, 0.24]
@export var attack_lunge_impulses: Array[float] = [190.0, 220.0, 320.0]
@export var heavy_windup_duration: float = 0.14
@export var heavy_active_duration: float = 0.16
@export var heavy_recover_duration: float = 0.22
@export var heavy_dash_speed: float = 920.0

@export_group("Parry")
@export var parry_enabled: bool = true
@export var parry_window: float = 0.18
@export var parry_cooldown: float = 0.4
@export var parry_tenaga_reward: float = 20.0
@export var parry_stagger_duration: float = 1.2

@export_group("HP dan Resource")
@export var starting_hp: int = 100
@export var max_hp_cap: int = 999
@export var hurt_iframe_duration: float = 1.0
@export var hurt_knockback: Vector2 = Vector2(260.0, -240.0)
@export var max_tenaga: float = 99.0
@export var tenaga_gain_per_hit: float = 8.0
@export var max_kegare: float = 100.0
@export var hyotan_max_charges: int = 3
@export var hyotan_heal_amount: int = 35
@export var hyotan_cast_duration: float = 1.0
