extends Node
class_name ScoreTracker

# Dictionary so we can support "sparse arrays"
var score: Dictionary[int, int] = {}

func _ready() -> void:
    GameEvents.player_connect.connect(_on_player_connect)

func increment_score(device_id: int):
    score[device_id] = score[device_id] + 1
    GameEvents.score_changed.emit(score)

func reset_score():
    score = {}

func _on_player_connect(device_id: int, _player: Player):
    score[device_id] = 0
    
