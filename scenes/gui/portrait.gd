extends Node2D
@export var device_index: int
@export var attached_player: Player
@export var player_manager: PlayerManager

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    GameEvents.score_changed.connect(_on_score_changed)
    visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    # Always check for new player instances
    check_attached_players()
    
    if attached_player == null:
        visible = false
    else:
        visible = true
        if attached_player.is_alive:
            $RespawnTimerLabel.visible = false
            # TODO Show portrait
        else:
            $RespawnTimerLabel.visible = true
            $RespawnTimerLabel.text = str(int(attached_player.respawn_timer.time_left))


func _on_score_changed(scores: Dictionary[int, int]):
    if attached_player != null:
        if attached_player.device_id in scores:
            $ScoreLabel.text = str(scores[attached_player.device_id])
    
func check_attached_players():
    if player_manager != null:
        var player_at_device_index = player_manager.device_to_player.get(self.device_index)
        if player_at_device_index != null:
            self.attached_player = player_at_device_index
