extends Node
class_name ScoreTracker

# Dictionary so we can support "sparse arrays"
var score: Dictionary[int, int] = {}
@export var max_score: int = 5;

func _ready() -> void:
    GameEvents.player_connect.connect(_on_player_connect)
    GameEvents.player_disconnect.connect(_on_player_disconnect)

func increment_score(device_id: int):
    score[device_id] = score[device_id] + 1
    GameEvents.score_changed.emit(score)
    
    if (score[device_id] >= max_score):
        GameEvents.game_finished.emit(score)

func reset_score():
    score = {}

func _on_player_connect(device_id: int, _player: Player):
    if not score.has(device_id):
        score[device_id] = 0
    
func _on_player_disconnect(_device_id: int, _player: Player):
    pass
    # score.erase(device_id)
