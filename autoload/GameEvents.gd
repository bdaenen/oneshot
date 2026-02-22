@tool
extends Node

@warning_ignore_start("unused_signal")
signal player_connect(device: int, player: Player)
signal player_disconnect(device: int, player: Player)
signal player_hit(player_firing: Player, player_hit: Player, impact_pos: Vector2)
signal gun_fired(player: Player, shot_dir: Vector2, impact_pos: Vector2, collider)
signal gun_picked_up(player: Player)
signal dodge_performed(player: Player)
signal score_changed(score: Dictionary[int, int])
signal game_start()
signal game_idle()
signal game_finished(score: Dictionary[int, int])
signal game_restart()
@warning_ignore_restore("unused_signal")

var game_scene = preload("res://scenes/arena.tscn")
var tutorial_scene = preload("res://scenes/tutorial/how_to_play.tscn")

func _ready():
    _connect_global_signal_handlers()
    self.process_mode = Node.PROCESS_MODE_ALWAYS

func _connect_global_signal_handlers():
    player_hit.connect(
        func(_player_firing: Player, _player_hit: Player, _impact_pos: Vector2):
            stop(.05)
    )
    game_idle.connect(
        _on_game_idle
    )
    game_start.connect(
        _on_game_start
    )
    game_restart.connect(_on_game_restart)
    print('reconnecting')

var _timer := 0.0
var _restore_to := 1.0

func stop(duration: float, time_scale := 0.05) -> void:
    _restore_to = Engine.time_scale
    Engine.time_scale = time_scale
    _timer = max(_timer, duration)

func _process(delta: float) -> void:
    if not Engine.is_editor_hint() and Input.is_action_just_pressed("escape"):
        get_tree().quit()
    if _timer <= 0.0:
        return
    _timer -= delta / max(Engine.time_scale, 0.001) # so it counts down in real time-ish
    if _timer <= 0.0:
        Engine.time_scale = _restore_to

func _on_game_idle() -> void:
    disconnect_all()
    get_tree().call_deferred("change_scene_to_packed", tutorial_scene)
    call_deferred("_connect_global_signal_handlers")

func _on_game_start() -> void:
    disconnect_all()
    get_tree().call_deferred("change_scene_to_packed", game_scene)
    call_deferred("_connect_global_signal_handlers")
    
func _on_game_restart() -> void:
    disconnect_all()
    get_tree().paused = false
    get_tree().call_deferred("change_scene_to_packed", game_scene)
    call_deferred("_connect_global_signal_handlers")

func disconnect_all() -> void:
    disconnect_signal(player_connect)
    disconnect_signal(player_disconnect)
    disconnect_signal(player_hit)
    disconnect_signal(gun_fired)
    disconnect_signal(gun_picked_up)
    disconnect_signal(score_changed)
    disconnect_signal(game_start)
    disconnect_signal(game_idle)
    disconnect_signal(game_finished)
    disconnect_signal(game_restart)

func disconnect_signal(s: Signal) -> void:
    for c in s.get_connections():
        s.disconnect(c.callable)
