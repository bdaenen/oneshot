extends Node
class_name ScoreTracker

# Dictionary so we can support "sparse arrays"
var score: Dictionary[int, int] = {}

func _ready() -> void:
    GameEvents.player_connect.connect(_on_player_connect)
    GameEvents.player_disconnect.connect(_on_player_disconnect)

func increment_score(device_id: int):
    score[device_id] = score[device_id] + 1
    GameEvents.score_changed.emit(score)

func reset_score():
    score = {}

func _on_player_connect(device_id: int, _player: Player):
    if not score.has(device_id):
        score[device_id] = 0
    
func _on_player_disconnect(device_id: int, _player: Player):
    pass
    # score.erase(device_id)
