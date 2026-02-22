class_name ScoreBoard
extends Control
@onready var vbox_container: VBoxContainer = $MarginContainer/Panel/VBoxContainer/MarginContainer/VBoxContainer
@export var score_row_scene: PackedScene
@onready var reset_time: Label = $MarginContainer/Panel/VBoxContainer/MarginContainer3/ResetTime/Label

var rows: Array[ScoreBoardRow] = []
var device_id_material_map: Dictionary[int, ShaderMaterial] = {}

func _ready():
    GameEvents.score_changed.connect(_on_score_changed)
    GameEvents.player_connect.connect(_on_player_join)
    GameEvents.player_disconnect.connect(_on_player_leave)
    
func _on_score_changed(score: Dictionary[int, int]):
    var player_names = score.keys()
    player_names.sort_custom(func(a, b):
        return score[a] > score[b]
    )
    for i in range(player_names.size()):
        var row: ScoreBoardRow = rows.get(i)
        var device_id = player_names.get(i)
        row.name_label.text = 'player%s' % device_id
        row.score_label.text = str(score.get(device_id))
        row.material = device_id_material_map.get(device_id)
        
        
func _on_player_join(device_id: int, player: Player):
    var new_row: ScoreBoardRow = score_row_scene.instantiate()
    vbox_container.add_child(new_row)
    new_row.name_label.text = 'Player %d' % device_id
    new_row.score_label.text = '0'
    new_row.size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND
    device_id_material_map[device_id] = player.get_player_material()
    new_row.material = player.get_player_material()
    rows.append(new_row)

func update_next_round_counter(seconds: float):
    reset_time.text = "Next round in %d..." % ceil(seconds)

func _on_player_leave(_device_id: int, _player: Player):
    print('player left, updating scoreboard')
    # TODO: do we even need to do this?
