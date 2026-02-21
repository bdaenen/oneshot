@tool
extends Camera2D
class_name CameraShake2D

@export var max_offset := Vector2(32.0, 18.0)  # pixels at full trauma
@export var max_roll := deg_to_rad(2.0)        # radians at full trauma (keep subtle)
@export var trauma_decay := 2.5                # trauma per second
@export var noise_speed := 35.0
@export var trauma_power := 2.0                # 2 gives nicer falloff than 1
@export var base_zoom := Vector2(1, 1)
@export var zoom_punch := Vector2(0.06, 0.06) # amount added at full trauma
@export var zoom_return_speed := 10.0

var trauma := 0.0
var kick_offset := Vector2.ZERO

var _noise := FastNoiseLite.new()
var _t := 0.0

func _ready() -> void:
    _noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
    _noise.frequency = 0.8
    _noise.seed = randi()
    GameEvents.gun_fired.connect(func(_player, shot_dir, impact_pos, collider, impact_strength): consequential_shot(shot_dir, impact_pos, impact_strength))
    GameEvents.player_hit.connect(func(_firing_player, _hit_player, impact_point: Vector2): impact_shake(impact_point))
    # impact_pos: Vector2, kick_px: float, trauma_amount: float

func add_trauma(amount: float) -> void:
    trauma = clamp(trauma + amount, 0.0, 1.0)

# Direction should point in the direction you want the camera to move.
# For recoil, pass (-shot_direction).
func kick(direction: Vector2, strength_px: float, extra_trauma := 0.15) -> void:
    if direction.length() > 0.0001:
        kick_offset += direction.normalized() * strength_px
    add_trauma(extra_trauma)

func _process(dt: float) -> void:
    # decay
    trauma = max(trauma - trauma_decay * dt, 0.0)
    # let kick settle quickly (separate from trauma for snappy recoil)
    kick_offset = kick_offset.move_toward(Vector2.ZERO, 120.0 * dt)

    _t += dt * noise_speed
    var a := pow(trauma, trauma_power)
    var target_zoom := base_zoom - zoom_punch * a
    zoom = zoom.lerp(target_zoom, clamp(zoom_return_speed * dt, 0.0, 1.0))

    # noise in [-1, 1]
    var nx := _noise.get_noise_1d(_t + 10.0)
    var ny := _noise.get_noise_1d(_t + 20.0)
    var nr := _noise.get_noise_1d(_t + 30.0)

    offset = kick_offset + Vector2(nx * max_offset.x, ny * max_offset.y) * a
    rotation = (nr * max_roll) * a

# Effect to trigger on hit
func impact_shake(impact_pos: Vector2, kick_px: float = 36.0, trauma_amount: float = .75) -> void:
    # Direction from camera center to impact.
    # Choose sign depending on feel:
    # - kick_dir = (impact_pos - global_position)  pushes camera *toward* impact
    # - kick_dir = (global_position - impact_pos)  pushes camera *away* from impact (often feels like shockwave)
    var kick_dir := (global_position - impact_pos)
    if kick_dir.length() > 0.0001:
        kick(kick_dir, kick_px, trauma_amount)
    else:
        add_trauma(trauma_amount)

# Effect to trigger on hit
func consequential_shot(shot_dir: Vector2, impact_pos: Vector2, impact_strength := 1.0) -> void:
    # 1) recoil (small)
    if shot_dir.length() > 0.0001:
        kick(-shot_dir, 9.0, 0.12)

    # 2) impact (bigger, spatial)
    var from_impact := (global_position - impact_pos)
    if from_impact.length() > 0.0001:
        kick(from_impact.normalized(), lerp(16.0, 26.0, impact_strength), lerp(0.25, 0.55, impact_strength))
    else:
        add_trauma(lerp(0.25, 0.55, impact_strength))
