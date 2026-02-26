extends CharacterBody2D
class_name Player
@export var device_id: int = -1
@export var player_slot: int = 1
@export var bullet_impact_scene: PackedScene  # TODO get this from the equipped gun
@onready var sprite_body: Sprite2D = $SpriteManager/Body

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var dodge_timer: Timer = $DodgeTimer
@onready var respawn_timer: Timer = $RespawnTimer
@onready var shot_cooldown: Timer = $ShotCooldown  # Make sure we always have some cooldown even if gun respawns on top of the player
@onready var gun_origin: Node2D = $Hand/GunOrigin
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var sprite_manager: Node2D = $SpriteManager
@onready var hand: Sprite2D = $Hand
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var gun_sprite_2d: Sprite2D = $Hand/Sprite2D
@onready var body_sprite_2d: Sprite2D = $SpriteManager/Body

@onready var spawn_shader_material := sprite_2d.material as ShaderMaterial

var player_hue: float = 0.0
var is_alive: bool = true

# --- Normal movement ---
var move_speed := 260.0
var move_accel := 2200.0
var move_friction := 2600.0
var move = Vector2.ZERO
var last_move_dir := Vector2.RIGHT # defaults to right in case the first input is a dodge

# --- Dodge ---
var dodge_duration := 0.05
var dodge_peak_speed := 750.0
var dodge_end_speed := 250.0  # speed at the end of the dodge (often near move_speed)
var dodge_queued := false
var can_dodge := true
var dodging := false
var dodge_t := 0.0
var dodge_dir := Vector2.ZERO

# --- Aiming ---
var aim_raw := Vector2.ZERO
var aim_dir := Vector2.RIGHT
var turn_speed := 12.0 # radian/sec
# Snapback protection
var reverse_block_angle := deg_to_rad(140.0)
var reverse_min_strength := 0.75

# --- Fire ---
var can_fire := false;

var jump_queued := false

# Deadzones
const DEADZONE := 0.2
const AIM_DEADZONE := 0.2
const TRIGGER_DEADZONE := 0.1

func handle_input_event(event: InputEvent) -> void:
    # Make sure we only handle events meant for us
    var device := -2 # this means "no device". -1 is already taken for touch-emulated devices.
    if event is InputEventJoypadButton:
        device = (event as InputEventJoypadButton).device
    elif event is InputEventJoypadMotion:
        device = (event as InputEventJoypadMotion).device
    if device != device_id:
        return

    # If dead, don't handle input.
    # We might want to add some handling for e.g. readying for the next round here.
    if not is_alive:
        return;
        
    if event is InputEventJoypadMotion:
        var jm := event as InputEventJoypadMotion
        if jm.axis == JOY_AXIS_LEFT_X:
            move.x = _apply_deadzone(jm.axis_value, DEADZONE)
        if jm.axis == JOY_AXIS_LEFT_Y:
            move.y = _apply_deadzone(jm.axis_value, DEADZONE)
        # Aim deadzone is applied on the combined raw axis data
        if jm.axis == JOY_AXIS_RIGHT_X:
            aim_raw.x = jm.axis_value
        elif jm.axis == JOY_AXIS_RIGHT_Y:
            aim_raw.y = jm.axis_value

        # Triggers
        if jm.axis == JOY_AXIS_TRIGGER_RIGHT:
            if jm.axis_value > TRIGGER_DEADZONE:
                fire_gun()
        elif jm.axis == JOY_AXIS_TRIGGER_LEFT and jm.axis_value >= TRIGGER_DEADZONE and can_dodge:
            dodge_queued = true

    if event is InputEventJoypadButton:
        var jb := event as InputEventJoypadButton
        if jb.button_index == JOY_BUTTON_A and jb.pressed:
            jump_queued = true
            _play_spawn_animation()

func _physics_process(delta: float) -> void:
    if not is_alive:
        return

    if dodging:
        _process_dodge(delta)
    else:
        _process_movement(delta)
    _process_rotation(delta)
    if dodge_queued == true:
        _start_dodge()
    move_and_slide()

func _process_movement(delta):
    var desired : Vector2 = move * move_speed

    if move.length() > 0.01:
        velocity = velocity.move_toward(desired, move_accel * delta)
    else:
        velocity = velocity.move_toward(Vector2.ZERO, move_friction * delta)

    if (move):
        animation_player.speed_scale = velocity.length() / move_speed
        if move.x > 0:
            animation_player.play("walk-right")
        else:
            animation_player.play("walk-left")
    else:
        animation_player.play("idle-right" if sprite_body.flip_h else "idle-left")
    #if (move.length() > 0.1):
        #last_move_dir = move.normalized()
#
    #velocity = lerp(velocity, move * 300, 1.0)

func _process_dodge(delta) -> void:
    dodge_t += delta
    var t := dodge_t / dodge_duration

    if t >= 1.0:
        dodging = false
        return

    var k := _ease_out_cubic(t)
    var speed : float = lerp(dodge_peak_speed, dodge_end_speed, 1.0 - k)

    velocity = dodge_dir * speed

func _start_dodge() -> void:
    can_dodge = false
    dodge_queued = false
    dodge_timer.start()
    GameEvents.dodge_performed.emit(self)
    # Choose dodge direction priority: move -> aim -> last_move
    var dir := Vector2.ZERO
    if move.length() > 0.2:
        dir = move.normalized()
    elif aim_dir.length() > 0.0:
        dir = aim_dir.normalized()
    else:
        dir = last_move_dir.normalized()
    dodging = true
    dodge_t = 0.0
    dodge_dir = dir

func _process_rotation(delta):
    var v := aim_raw

    if v.length() >= AIM_DEADZONE:
        aim_dir = v.normalized()

    var strength := v.length()

    if strength >= AIM_DEADZONE:
        var candidate := v / strength
        var angle_diff = abs(wrapf(candidate.angle() - aim_dir.angle(), -PI, PI))

        # If it looks like an almost-opposite direction but not strongly pushed, ignore it.
        # This prevents snapback issues.
        if angle_diff > reverse_block_angle and strength < reverse_min_strength:
            pass
        else:
            aim_dir = candidate
            hand.rotation = lerp_angle(hand.rotation, aim_dir.angle() + PI, clamp(turn_speed * delta, 0.0, 1.0))
            if cos(hand.rotation) >= 0:
                gun_sprite_2d.flip_v = false
                gun_sprite_2d.offset.y = -12
                gun_origin.position = Vector2(-21, -6)
            else:
                gun_sprite_2d.flip_v = true
                gun_sprite_2d.offset.y = -5
                gun_origin.position = Vector2(-21, 0)

func _apply_deadzone(v: float, dz: float) -> float:
    return 0.0 if abs(v) < dz else v

func fire_gun():
    if shot_cooldown.is_stopped() and can_fire:
        trigger_flash()
        var space := get_world_2d().direct_space_state
        var cast_range = 2000
        var shot_trajectory = gun_origin.global_position + aim_dir * cast_range
        var query := PhysicsRayQueryParameters2D.create(gun_origin.global_position, shot_trajectory)
        query.collision_mask = 3 # TODO use something like ProjectSettings.get_setting("layer_names/2d_physics/layer_" + str(i))
        query.exclude = [get_rid()]
        var hit := space.intersect_ray(query)
        if hit.has("position"):
            var hit_pos: Vector2 = hit.position
            var collider = hit.collider
            if collider is Player:
                GameEvents.player_hit.emit(self, collider as Player, hit_pos)

            # TODO make player get the right bullet impact depending on equipped gun
            # Create bullet impact if collider is wall
            var bullet_impact = bullet_impact_scene.instantiate()
            get_tree().current_scene.add_child(bullet_impact)
            bullet_impact.position = hit_pos
            GameEvents.gun_fired.emit(self, aim_dir, hit_pos, collider)
            can_fire = false
            gun_sprite_2d.hide()
        shot_cooldown.start()
        # TODO: After firing the gun, the recoil is so strong that the gun goes flying, ricocheting off the walls.
        # TODO: Make the gun only available for X seconds. After that, the gun autofires (nerve-induced).

    
func pickup_gun(_gun: Gun) -> void:
    can_fire = true
    gun_sprite_2d.show()
    

func kill() -> void:
    animation_player.play("death")
    collision_shape_2d.disabled = true
    z_index = 0
    is_alive = false;

# ------- TODO refactor
func trigger_flash():
    var flash_rect := get_tree().current_scene.get_node("Game/PostFX/GunFlashRect")
    var mat := flash_rect.material as ShaderMaterial
    var uv = position / get_viewport_rect().size

    mat.set_shader_parameter("gun_uv", uv)
    mat.set_shader_parameter("gun_dir_uv", aim_dir)
    mat.set_shader_parameter("flash", 1.0)

    # fade out
    create_tween().tween_property(
        mat, "shader_parameter/flash", 0.0, 0.33
    )

func _on_dodge_timer_timeout() -> void:
    can_dodge = true

func _ease_out_cubic(t: float) -> float:
    var u := 1.0 - t
    return 1.0 - (u * u * u)

func _play_spawn_animation():
    if !spawn_shader_material == null:
        spawn_shader_material.set_shader_parameter("t", 0.0)
        create_tween().tween_property(spawn_shader_material, "shader_parameter/t", 1.0, 0.35)

func _ready() -> void:
    z_index = 1
    # Set the color of the body according to the player index
    player_hue = (player_slot / 4.0) - 1.0
    print("Setting player " + str(player_slot) + " hue to " + str(player_hue))
    body_sprite_2d.material = body_sprite_2d.material.duplicate()  # Make every material unique
    body_sprite_2d.material.set_shader_parameter("hue_shift", player_hue)
    _play_spawn_animation()
    
func get_player_material() -> ShaderMaterial:
    return body_sprite_2d.material
