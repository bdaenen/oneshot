class_name GunManager
extends Node2D

@export var gun_scene: PackedScene
var gun_launch_force_min: float = 500.0
var gun_launch_force_max: float = 1000.0
var gun_launch_angular_force: float = 20.0

func _ready() -> void:
    GameEvents.gun_fired.connect(_on_gun_fire)

func spawn_gun(spawn_position: Vector2, velocity: Vector2 = Vector2.ZERO, rotation_force: float = 0.0):
    if gun_scene == null:
        push_error("Gun scene not assigned!")
        return

    var gun_instance: Gun = gun_scene.instantiate()
    add_child(gun_instance)
    
    gun_instance.global_position = spawn_position
    gun_instance.pickup.connect(_on_gun_pickup)
    gun_instance.call_deferred("apply_impulse", velocity)
    gun_instance.angular_velocity = rotation_force

func _on_gun_pickup(player: Player, gun: Gun):
    player.pickup_gun(gun)
    gun.queue_free()
    
func _on_gun_fire(player: Player, _shot_dir: Vector2, _impact_pos: Vector2, _collider):
    var random_dir: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
    var player_pos: Vector2 = player.global_position
    var offset = player.collision_shape_2d.shape.radius + 60
    var spawn_position = player_pos + (random_dir * offset)
    var launch_force = randf_range(gun_launch_force_min, gun_launch_force_max) * random_dir
    print(launch_force)
    spawn_gun(spawn_position, launch_force, gun_launch_angular_force)
