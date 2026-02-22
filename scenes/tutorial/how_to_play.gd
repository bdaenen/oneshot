extends Node2D

func _ready():
    GameEvents.player_connect.connect(func(_device, _player):
        GameEvents.game_start.emit()
    )
