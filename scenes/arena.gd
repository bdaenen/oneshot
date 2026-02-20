extends Node2D

@export var gun_scene: PackedScene
@export var spawn_width: float = 800.0
@export var spawn_height: float = 600.0

@onready var gun_spawn_area: Area2D = $GunSpawnArea
@onready var gun_spawn_area_shape: CollisionShape2D = $GunSpawnArea/CollisionShape2D

var rng := RandomNumberGenerator.new()
var gun_instance: Gun = null

func _ready():
    rng.randomize()
    spawn_gun()

func spawn_gun():
    if gun_scene == null:
        push_error("Gun scene not assigned!")
        return

    gun_instance = gun_scene.instantiate()
    add_child(gun_instance)
    
    var rect_shape := gun_spawn_area_shape.shape as RectangleShape2D
    var extents = rect_shape.extents
    
    gun_instance.area_2d.connect("body_entered", _on_gun_pickup)
    var local_offset = Vector2(
        rng.randf_range(-extents.x, extents.x),
        rng.randf_range(-extents.y, extents.y)
    )
    
    gun_instance.global_position = gun_spawn_area.to_global(local_offset)

func _on_gun_pickup(body: Node2D):
    var player: Player = body as Player
    player.pickup_gun(gun_instance)
    gun_instance.queue_free()
