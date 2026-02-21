class_name ScoreBoard
extends Control
@onready var vbox_container: VBoxContainer = $MarginContainer/Panel/VBoxContainer/MarginContainer/VBoxContainer
@export var score_row_scene: PackedScene

var rows: Array[ScoreBoardRow] = []

func _ready():
    GameEvents.score_changed.connect(_on_score_changed)
    GameEvents.player_connect.connect(_on_player_join)
    GameEvents.player_disconnect.connect(_on_player_leave)
    
func _on_score_changed(score: Dictionary[int, int]):
    var player_names = score.keys()
    player_names.sort_custom(func(a, b):
        return score[a] > score[b]
    )
    for i in range(rows.size()):
        var row: ScoreBoardRow = rows[i]
        var device_id = player_names[i]
        row.name_label.text = 'player%s' % device_id
        row.score_label.text = str(score.get(device_id))
        
func _on_player_join(device_id: int, _player: Player):
    print('player joined, updating scoreboard')
    var new_row: ScoreBoardRow = score_row_scene.instantiate()
    vbox_container.add_child(new_row)
    new_row.name_label.text = 'Player %d' % device_id
    new_row.score_label.text = '0'
    new_row.size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND

    rows.append(new_row)

func _on_player_leave(device_id: int, _player: Player):
    print('player left, updating scoreboard')
    # TODO: do we need to even do this?
