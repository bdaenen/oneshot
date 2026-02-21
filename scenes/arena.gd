extends Node2D

@export var gun_scene: PackedScene
@onready var gun_spawn_locations: Node2D = $GunSpawnLocations

var gun_instance: Gun = null

func _ready():
    $PostFX.visible = true
    spawn_gun()

func spawn_gun():
    if gun_scene == null:
        push_error("Gun scene not assigned!")
        return

    gun_instance = gun_scene.instantiate()
    add_child(gun_instance)
    
    var area_index: int = randi_range(0, gun_spawn_locations.get_child_count()-1)
    var spawn_area: GunSpawnArea = gun_spawn_locations.get_child(area_index)
    var spawn_location: Vector2 = spawn_area.get_random_location()
    gun_instance.global_position = spawn_location
    gun_instance.area_2d.connect("body_entered", _on_gun_pickup)

func _on_gun_pickup(body: Node2D):
    var player: Player = body as Player
    player.pickup_gun(gun_instance)
    gun_instance.queue_free()
