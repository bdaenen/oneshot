extends CharacterBody2D
class_name Player
@export var device_id: int = -1
@export var player_slot: int = 1
@export var turn_speed := 12.0 # radians/sec; try 8..20
@export var bullet_impact_scene: PackedScene  # TODO get this from the equipped gun
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var shot_cooldown: Timer = $ShotCooldown  # Make sure we always have some cooldown even if gun respawns on top of the player

# Snapback protection
var reverse_block_angle := deg_to_rad(140.0)
# If the angle diff is larger than the above deg, the input has to hit .75 of the axis.
var reverse_min_strength := 0.75

var move_x := 0.0
var move_y := 0.0
var aim_raw := Vector2.ZERO
var aim_dir := Vector2.ZERO

var jump_queued := false

# Tuning
const DEADZONE := 0.2
const AIM_DEADZONE := 0.2

func handle_input_event(event: InputEvent) -> void:
    # Make sure we only handle events meant for us
    var dev := -2
    if event is InputEventJoypadButton:
        dev = (event as InputEventJoypadButton).device
    elif event is InputEventJoypadMotion:
        dev = (event as InputEventJoypadMotion).device
    if dev != device_id:
        return

    if event is InputEventJoypadMotion:
        var jm := event as InputEventJoypadMotion
        if jm.axis == JOY_AXIS_LEFT_X:
            move_x = _apply_deadzone(jm.axis_value, DEADZONE)
        if jm.axis == JOY_AXIS_LEFT_Y:
            move_y = _apply_deadzone(jm.axis_value, DEADZONE)
        if jm.axis == JOY_AXIS_RIGHT_X:
            aim_raw.x = jm.axis_value
        elif jm.axis == JOY_AXIS_RIGHT_Y:
            aim_raw.y = jm.axis_value
            
        # Triggers
        if jm.axis == JOY_AXIS_TRIGGER_RIGHT:
            if jm.axis_value > 0:
                fire_gun()

    if event is InputEventJoypadButton:
        var jb := event as InputEventJoypadButton
        if jb.button_index == JOY_BUTTON_A and jb.pressed:
            jump_queued = true

func _physics_process(delta: float) -> void:
    _process_movement(delta)
    #_process_rotation(delta)
    var v := aim_raw

    if v.length() >= AIM_DEADZONE:
        aim_dir = v.normalized()

    var strength := v.length()

    if strength >= AIM_DEADZONE:
        var candidate := v / strength
        var angle_diff = abs(wrapf(candidate.angle() - aim_dir.angle(), -PI, PI))

        # If it looks like an almost-opposite direction but not strongly pushed, ignore it.
        if angle_diff > reverse_block_angle and strength < reverse_min_strength:
            pass
        else:
            aim_dir = candidate
            rotation = lerp_angle(rotation, aim_dir.angle() + PI/2, clamp(turn_speed * delta, 0.0, 1.0))
    move_and_slide()

func _process_movement(_delta):
    var movement_input := Vector2(move_x, move_y)
    velocity = lerp(velocity, movement_input * 300, 1.0)

func _process_rotation(delta):
    var v := aim_raw

    if v.length() >= AIM_DEADZONE:
        aim_dir = v.normalized()

    rotation = lerp_angle(rotation, aim_dir.angle() + PI/2, clamp(turn_speed * delta, 0.0, 1.0))

func _apply_deadzone(v: float, dz: float) -> float:
    return 0.0 if abs(v) < dz else v
    
func fire_gun():
    if shot_cooldown.is_stopped():
        trigger_flash()
        var space := get_world_2d().direct_space_state
        var range = 2000
        var shot_trajectory = position + aim_dir * range
        var query := PhysicsRayQueryParameters2D.create(position, shot_trajectory)
        query.collision_mask = 3 # TODO use something like ProjectSettings.get_setting("layer_names/2d_physics/layer_" + str(i))
        query.exclude = [get_rid()]
        var hit := space.intersect_ray(query)
        if hit.has("position"):
            var hit_pos: Vector2 = hit["position"]
            var collider = hit["collider"]
            
            # TODO handle collider
            
            # TODO make player get the right bullet impact depending on equipped gun
            # Create bullet impact if collider is wall
            var bullet_impact = bullet_impact_scene.instantiate()
            get_tree().current_scene.add_child(bullet_impact)
            bullet_impact.position = hit_pos
        shot_cooldown.start()
    
    
func pickup_gun(_gun: Gun) -> void:
    sprite_2d.frame = 1


# ------- TODO refactor
func trigger_flash():
    var flash_rect := get_tree().current_scene.get_node("PostFX/GunFlashRect")
    var mat := flash_rect.material as ShaderMaterial
    var uv = position / get_viewport_rect().size

    mat.set_shader_parameter("gun_uv", uv)
    mat.set_shader_parameter("gun_dir_uv", aim_dir)
    mat.set_shader_parameter("flash", 1.0)

    # fade out
    create_tween().tween_property(
        mat, "shader_parameter/flash", 0.0, 0.33
    )
