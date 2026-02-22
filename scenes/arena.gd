extends Node2D

@onready var gun_spawn_locations: Node2D = $GunSpawnLocations
@onready var player_manager: PlayerManager = $PlayerManager
@onready var score_board: ScoreBoard = $UI/ScoreBoard
@onready var post_fx: CanvasLayer = $PostFX
@onready var gun_manager: GunManager = $GunManager
@onready var score_tracker: ScoreTracker = $ScoreTracker

var gun_instance: Gun = null
var victory_score: int = 5
var round_started: bool = false

func _ready():
    post_fx.show()
    score_board.hide()
    var area_index: int = randi_range(0, gun_spawn_locations.get_child_count()-1)
    var spawn_area: GunSpawnArea = gun_spawn_locations.get_child(area_index)
    var spawn_location: Vector2 = spawn_area.get_random_location()
    gun_manager.spawn_gun(spawn_location)
    GameEvents.player_hit.connect(_on_player_hit)
    
func _process(_delta) -> void:
    if player_manager.get_player_count() > 1:
        round_started = true;
        # TODO: add UI for ready screen
        
func _on_player_hit(firing_player: Player, _hit_player: Player, _impact_point) -> void:
    score_tracker.increment_score(firing_player.device_id)
    if score_tracker.score.get(firing_player.device_id) >= victory_score:
        post_fx.hide()
        score_board.show()
        get_tree().paused = true
        
        print('a winrar is you')
        
        pass
