class_name Player
extends CharacterBody2D

enum State {
	idle,
	run,
	death,
	disabled
}

@onready var state = StateMachine.new(self, State)
# @onready var white = WhiteSprite.create($Direction/AnimatedSprite2D)

signal jumped
signal killed
var _hurt_boxes = []
func _ready() -> void:
	Game.player = self
	# slope
	floor_max_angle = deg_to_rad(49)
	floor_constant_speed = true
	floor_snap_length = 12.0
	floor_stop_on_slope = true

func _idle_enter():
	pass

var bfloor = Buffer.new()
var bjump = Buffer.new()

var can_double_jump = true
var prevent_jump = false
func _idle_physics(delta):
	_check_hurtboxes()
	# input
	var input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down", 0.5)
	input.y = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down", 0.8).y
	if absf(input.x) < 0.15: input.x = 0.0
	if absf(input.y) < 0.15: input.y = 0.0
	# sensors
	var crouch = input.y > 0 and is_on_floor() and input.x == 0
	var aim_up = input.y < 0
	var aim_down = not is_on_floor() and input.y > 0
	if is_on_floor(): bfloor.queue()
	# gravity
	var gravity = 550
	velocity.y += gravity * delta
	velocity.y = min(velocity.y, 278)
	# jump
	if is_on_floor(): can_double_jump = true
	if Input.is_action_just_pressed("jump"):
		if bfloor.is_queued():
			jump()
		elif can_double_jump:
			can_double_jump = false
			jump()
		else:
			bjump.queue()
	if is_on_floor() and bjump.is_queued():
		jump()
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.2
	# drop platform
	if is_on_floor() and Input.is_action_pressed("ui_down") and Input.is_action_just_pressed("jump"):
		drop_platform()
	# run
	if not bstun.is_queued():
		var speed = 80
		if crouch: velocity.x = 0
		elif input.x: velocity.x = sign(input.x) * speed
		else: velocity.x = 0
	# knockback
	if knockback_duration > 0:
		if knockback_mask.x: velocity.x = knockback_force.x
		if knockback_mask.y: velocity.y = knockback_force.y
		knockback_duration -= delta
	# animate
	if input.x: $Direction.scale.x = sign(input.x)
	
	if input.x: $Direction/Anim/AnimationPlayer.play("walk")
	else: $Direction/Anim/AnimationPlayer.play("idle")
	# move
	move_and_slide()
	# fix
	if prevent_jump and velocity.y < 30: velocity.y = 30
	detect_hit_ground()

func _check_hurtboxes():
	# receive damage by _hurt_boxes[]
	if _hurt_boxes.size():
		var box = _hurt_boxes[0]
		hurt(box)

var _is_dropping_platform
func drop_platform(down_force = 55):
	if not _is_dropping_platform:
		velocity.y = down_force
		_is_dropping_platform = true
		set_collision_mask_value(2, false)
		await get_tree().create_timer(0.1).timeout
		set_collision_mask_value(2, true)
		_is_dropping_platform = false

var _last_velocity: Vector2
func detect_hit_ground():
	if _last_velocity.y > 240 and velocity.y <= 0:
		#spawn_hit_ground_effect()
		pass
	_last_velocity = velocity

func jump():
	# var jump_height = 58
	var jump_force = 252
	bfloor.clear()
	bjump.clear()
	velocity.y = -jump_force
	jumped.emit()

func get_direction():
	return 1 if $Direction.scale.x > 0 else -1

var knockback_force: Vector2
var knockback_duration: float
var knockback_mask: Vector2
func apply_knockback(force: Vector2, duration: float, mask: Vector2 = Vector2.ONE):
	if knockback_duration > duration: return
	knockback_duration = duration
	knockback_force = force
	knockback_mask = mask

var was_on_floor
var blastdir = Buffer.new(0.15)
var _last_direction = 1
func _idle_process(delta):
	# turn around
	var current_direction = get_direction()
	if current_direction != _last_direction:
		#anim.play("gun-turn-around", 1.0, true)
		blastdir.queue()
	_last_direction = get_direction()

func _idle_exit():
	pass

signal hurted
var bstun = Buffer.new()
var binmunity = Buffer.new(.5)
func hurt(box):
	if box.has_method("_on_hurt_player"):
		box.call('_on_hurt_player')
	if state.at(State.disabled): return
	if binmunity.is_queued(): return
	hurted.emit()
	binmunity.queue()
	var dirx = global_position.x - box.global_position.x
	#if box is Bullet: dirx = box.direction.x
	apply_knockback(Vector2(util.sign(dirx), -1) * Vector2(40, 85), 0.1)
	bstun.queue(0.45)
	# effect
	await get_tree().create_timer(0.15).timeout
	#white.flick()

func is_disabled():
	return state.at(State.disabled)

func disable():
	state.go(State.disabled)

func enable():
	state.go(State.idle)
