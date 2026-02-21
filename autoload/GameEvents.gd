extends Node

@warning_ignore("unused_signal")
signal gun_fired(player: Player, shot_dir: Vector2, impact_pos: Vector2, collider)
@warning_ignore("unused_signal")
signal player_joined(device: int, player: Player);

signal player_hit(player_firing: Player, player_hit: Player, impact_pos: Vector2)


func _ready():
    player_hit.connect(
        func(_player_firing: Player, _player_hit: Player, _impact_pos: Vector2):
            stop(.05)
    )

var _timer := 0.0
var _restore_to := 1.0

func stop(duration: float, time_scale := 0.05) -> void:
    _restore_to = Engine.time_scale
    Engine.time_scale = time_scale
    _timer = max(_timer, duration)

func _process(delta: float) -> void:
    if _timer <= 0.0:
        return
    _timer -= delta / max(Engine.time_scale, 0.001) # so it counts down in real time-ish
    if _timer <= 0.0:
        Engine.time_scale = _restore_to
