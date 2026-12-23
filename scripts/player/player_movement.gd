class_name PlayerMovement
extends Node
## Mengelola gerak Player: lari, lompat variabel, coyote/buffer, dash i-frame, pogo, dan kemampuan terkunci.

signal dash_started
signal dash_ended

var owner_body: CharacterBody2D
var config: PlayerConfig
var health: PlayerHealth

var facing_dir: int = 1
var is_dashing: bool = false
var is_wall_sliding: bool = false
var is_gliding: bool = false
var is_flying: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_iframe_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _was_on_floor: bool = false
var _double_dash_available: bool = false


## Menginisialisasi referensi body, config, dan komponen kesehatan.
func setup(p_owner: CharacterBody2D, p_config: PlayerConfig, p_health: PlayerHealth) -> void:
	owner_body = p_owner
	config = p_config
	health = p_health


## Memperbarui seluruh timer toleransi dan memproses fisika gerak Player.
func process_movement(delta: float, input_locked: bool, move_slow_multiplier: float = 1.0) -> void:
	if owner_body == null or config == null:
		return

	_update_timers(delta)

	var on_floor: bool = owner_body.is_on_floor()
	if on_floor:
		_coyote_timer = config.coyote_time
		is_wall_sliding = false
		is_gliding = false
		is_flying = false
		_double_dash_available = _has_flag(&"can_double_dash")
	elif _was_on_floor and owner_body.velocity.y >= 0.0:
		_coyote_timer = config.coyote_time
	_was_on_floor = on_floor

	if not input_locked and Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = config.jump_buffer_time

	var move_x: float = 0.0
	var move_y: float = 0.0
	if not input_locked:
		move_x = Input.get_axis("move_left", "move_right")
		move_y = Input.get_axis("move_up", "move_down")
		if move_x != 0.0 and not is_dashing:
			facing_dir = 1 if move_x > 0.0 else -1

	if is_dashing:
		_process_dash_motion(delta)
	elif _has_flag(&"can_fly") and not input_locked and not on_floor and Input.is_action_pressed("move_up"):
		is_flying = true
		owner_body.velocity = Vector2(move_x, move_y if move_y != 0.0 else -1.0).normalized() * config.fly_speed
	else:
		is_flying = false
		_process_standard_motion(delta, move_x, on_floor, input_locked, move_slow_multiplier)

	owner_body.move_and_slide()


## Memicu dash (atau dash kedua bila Dash Ganda aktif) ke arah hadap saat ini.
func try_dash() -> bool:
	if config == null or owner_body == null:
		return false
	if is_dashing:
		return false
	var using_double_dash: bool = false
	if _dash_cooldown_timer > 0.0:
		if _has_flag(&"can_double_dash") and _double_dash_available:
			using_double_dash = true
			_double_dash_available = false
		else:
			return false

	var input_x: float = Input.get_axis("move_left", "move_right")
	if input_x != 0.0:
		facing_dir = 1 if input_x > 0.0 else -1

	is_dashing = true
	is_wall_sliding = false
	is_gliding = false
	_dash_timer = config.dash_duration
	_dash_iframe_timer = config.dash_iframe_duration
	_dash_cooldown_timer = 0.4 if using_double_dash else config.dash_cooldown
	owner_body.velocity = Vector2(float(facing_dir) * config.dash_speed, 0.0)

	if health != null:
		health.set_dash_invincible(true)
	dash_started.emit()
	return true


## Memberikan pantulan ke atas saat serangan pogo mengenai musuh atau duri.
func apply_pogo_bounce() -> void:
	if owner_body == null or config == null:
		return
	owner_body.velocity.y = config.pogo_bounce_velocity
	is_gliding = false


## Memberikan dorongan maju singkat saat melakukan kombo darat.
func apply_attack_impulse(impulse_speed: float) -> void:
	if owner_body == null or is_dashing:
		return
	owner_body.velocity.x = float(facing_dir) * impulse_speed


## Memberikan knockback ketika Player terkena serangan musuh.
func apply_knockback(knockback: Vector2) -> void:
	if owner_body == null:
		return
	is_dashing = false
	owner_body.velocity = knockback


## Mengembalikan label state gerak untuk ditampilkan di HUD debug.
func get_state_label() -> String:
	if is_dashing:
		return "DASH"
	if is_flying:
		return "FLY"
	if is_wall_sliding:
		return "WALL_SLIDE"
	if is_gliding:
		return "GLIDE"
	if owner_body == null:
		return "IDLE"
	if not owner_body.is_on_floor():
		return "JUMP" if owner_body.velocity.y < 0.0 else "FALL"
	if absf(owner_body.velocity.x) > 15.0:
		return "RUN"
	return "IDLE"


## Mengecek flag kemampuan gerak gabungan dari PlayerConfig (override uji) dan BodyPartManager.
func _has_flag(flag_name: StringName) -> bool:
	if BodyPartManager.has_movement_flag(flag_name):
		return true
	if config == null:
		return false
	match flag_name:
		&"can_wall_cling":
			return config.can_wall_cling
		&"can_glide":
			return config.can_glide
		&"can_fly":
			return config.can_fly
	return false
func _update_timers(delta: float) -> void:
	if _coyote_timer > 0.0:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	if _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer = maxf(0.0, _dash_cooldown_timer - delta)
	if _dash_iframe_timer > 0.0:
		_dash_iframe_timer = maxf(0.0, _dash_iframe_timer - delta)
		if _dash_iframe_timer <= 0.0 and health != null:
			health.set_dash_invincible(false)


## Menjalankan gerak horizontal konstan selama durasi dash aktif.
func _process_dash_motion(delta: float) -> void:
	_dash_timer -= delta
	owner_body.velocity.y = 0.0
	if _dash_timer <= 0.0:
		is_dashing = false
		owner_body.velocity.x *= 0.45
		dash_ended.emit()


## Menghitung percepatan, gravitasi, lompat variabel, wall slide/jump, dan glide.
func _process_standard_motion(
		delta: float,
		move_x: float,
		on_floor: bool,
		input_locked: bool,
		move_slow_multiplier: float
) -> void:
	# Gravitasi dan pembatasan kecepatan jatuh
	if not on_floor:
		var grav_mult: float = config.fall_gravity_multiplier if owner_body.velocity.y > 0.0 else 1.0
		owner_body.velocity.y += config.gravity * grav_mult * delta
		owner_body.velocity.y = minf(owner_body.velocity.y, config.max_fall_speed)

	# Wall slide terkunci oleh flag kemampuan can_wall_cling (P3)
	is_wall_sliding = false
	if _has_flag(&"can_wall_cling") and not on_floor and owner_body.is_on_wall() and owner_body.velocity.y > 0.0:
		if move_x != 0.0:
			is_wall_sliding = true
			owner_body.velocity.y = minf(owner_body.velocity.y, config.wall_slide_speed)

	# Glide terkunci oleh flag kemampuan can_glide (P3)
	is_gliding = false
	if _has_flag(&"can_glide") and not on_floor and not is_wall_sliding and owner_body.velocity.y > 0.0:
		if not input_locked and Input.is_action_pressed("jump"):
			is_gliding = true
			owner_body.velocity.y = minf(owner_body.velocity.y, config.glide_max_fall_speed)

	# Eksekusi lompat biasa (coyote + buffer) atau wall jump
	if _jump_buffer_timer > 0.0 and not input_locked:
		if _coyote_timer > 0.0:
			owner_body.velocity.y = config.jump_velocity
			_coyote_timer = 0.0
			_jump_buffer_timer = 0.0
		elif is_wall_sliding:
			var wall_normal: Vector2 = owner_body.get_wall_normal()
			owner_body.velocity.x = wall_normal.x * config.wall_jump_velocity.x
			owner_body.velocity.y = config.wall_jump_velocity.y
			facing_dir = 1 if wall_normal.x > 0.0 else -1
			_jump_buffer_timer = 0.0
			is_wall_sliding = false

	# Tinggi lompat variabel saat tombol dilepas lebih cepat
	if not input_locked and Input.is_action_just_released("jump") and owner_body.velocity.y < 0.0:
		owner_body.velocity.y *= config.jump_cut_multiplier

	# Akselerasi dan friksi horizontal
	var accel: float = config.ground_acceleration if on_floor else config.air_acceleration
	var fric: float = config.ground_friction if on_floor else config.air_friction
	var target_speed: float = move_x * config.move_speed * move_slow_multiplier
	if move_x != 0.0:
		owner_body.velocity.x = move_toward(owner_body.velocity.x, target_speed, accel * delta)
	else:
		owner_body.velocity.x = move_toward(owner_body.velocity.x, 0.0, fric * delta)
