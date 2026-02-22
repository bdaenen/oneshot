extends Node2D
@export var device_index: int
@export var attached_player: Player
@export var player_manager: PlayerManager
@onready var portrait_fill: Sprite2D = $Fill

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
            $Face.visible = true
            # TODO Show portrait
        else:
            $RespawnTimerLabel.visible = true
            $Face.visible = false
            $RespawnTimerLabel.text = str(int(attached_player.respawn_timer.time_left))


func _on_score_changed(scores: Dictionary[int, int]):
    if attached_player != null:
        if attached_player.device_id in scores:
            $ScoreLabel.text = str(scores[attached_player.device_id])
            
func attach_player(player):
    self.attached_player = player
    portrait_fill.material = portrait_fill.material.duplicate()  # Make every material unique
    portrait_fill.material.set_shader_parameter("hue_shift", player.player_hue + 0.15)
    
func check_attached_players():
    if player_manager != null:
        var player_at_device_index = player_manager.device_to_player.get(self.device_index)
        if player_at_device_index != null:
            attach_player(player_at_device_index)
