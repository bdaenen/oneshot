extends Node2D

@onready var gun_spawn_locations: Node2D = $Game/GunSpawnLocations
@onready var player_manager: PlayerManager = $Game/PlayerManager
@onready var score_board: ScoreBoard = $Game/UI/ScoreBoard
@onready var post_fx: CanvasLayer = $Game/PostFX
@onready var gun_manager: GunManager = $Game/GunManager
@onready var score_tracker: ScoreTracker = $Game/ScoreTracker
@onready var next_round_timer: Timer = $Game/UI/NextRoundTimer
@onready var gun_flash_rect: ColorRect = $Game/PostFX/GunFlashRect

var gun_instance: Gun = null

func _ready():
    post_fx.show()
    score_board.hide()
    var area_index: int = randi_range(0, gun_spawn_locations.get_child_count()-1)
    var spawn_area: GunSpawnArea = gun_spawn_locations.get_child(area_index)
    var spawn_location: Vector2 = spawn_area.get_random_location()
    gun_manager.spawn_gun(spawn_location)
    GameEvents.player_hit.connect(_on_player_hit)
    GameEvents.game_finished.connect(_on_game_finished)
    next_round_timer.timeout.connect(_on_next_round_timer)
    
func _process(_delta) -> void:
    if not next_round_timer.is_stopped():
        score_board.update_next_round_counter(next_round_timer.time_left)
        
        
func _on_player_hit(firing_player: Player, _hit_player: Player, _impact_point) -> void:
    score_tracker.increment_score(firing_player.device_id)

func _on_game_finished(_score: Dictionary[int, int]) -> void:
    post_fx.hide()
    score_board.show()
    next_round_timer.start()
    gun_flash_rect.material.set_shader_parameter("flash", 0.0)
    get_tree().paused = true
    
func _on_next_round_timer():
    score_board.update_next_round_counter(0)
    GameEvents.game_restart.emit()
