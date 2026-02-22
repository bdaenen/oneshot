extends Node2D
@export var player_manager: PlayerManager = null

# What is wrong with me???
func _ready() -> void:
    for child: Player in get_children():
        if OS.is_debug_build():
            child.respawn_timer.timeout.connect(player_manager._respawn_player.bind(child))
        else:
            child.queue_free()
