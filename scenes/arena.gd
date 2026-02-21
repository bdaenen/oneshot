extends Node2D

@onready var gun_spawn_locations: Node2D = $GunSpawnLocations
@onready var player_manager: PlayerManager = $PlayerManager

@onready var gun_manager: GunManager = $GunManager
var gun_instance: Gun = null
var round_started: bool = false

func _ready():
    $PostFX.visible = true
    var area_index: int = randi_range(0, gun_spawn_locations.get_child_count()-1)
    var spawn_area: GunSpawnArea = gun_spawn_locations.get_child(area_index)
    var spawn_location: Vector2 = spawn_area.get_random_location()
    #gun_manager.spawn_gun(spawn_location)
    gun_manager.spawn_gun(Vector2(-200, -200))
    GameEvents.player_hit.connect(_on_player_hit)
    
func _process(_delta) -> void:
    if player_manager.get_player_count() > 1:
        round_started = true;
        # TODO: add UI for ready screen
        
func _on_player_hit(firing_player: Player, hit_player: Player, impact_point) -> void:
    if (round_started and player_manager.get_player_count() == 1):
        # TODO: we have our winner, count the score
        pass
