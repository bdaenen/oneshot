extends Node2D

@onready var gun_spawn_locations: Node2D = $GunSpawnLocations
var gun_manager: GunManager;

var gun_instance: Gun = null

func _ready():
    $PostFX.visible = true
    var area_index: int = randi_range(0, gun_spawn_locations.get_child_count()-1)
    var spawn_area: GunSpawnArea = gun_spawn_locations.get_child(area_index)
    var spawn_location: Vector2 = spawn_area.get_random_location()
    gun_manager = $GunManager
    gun_manager.spawn_gun(spawn_location)
