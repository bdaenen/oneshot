class_name GunManager
extends Node2D

@export var gun_scene: PackedScene
var gun_launch_force_min: float = 500.0
var gun_launch_force_max: float = 1000.0
var gun_launch_angular_force: float = 20.0
var _last_gun_spawn := Vector2.ZERO

func _ready() -> void:
    GameEvents.gun_fired.connect(_on_gun_fire)
    GameEvents.player_disconnect.connect(_on_player_disconnect)

func spawn_gun(spawn_position: Vector2, velocity: Vector2 = Vector2.ZERO, rotation_force: float = 0.0):
    if gun_scene == null:
        push_error("Gun scene not assigned!")
        return

    var gun_instance: Gun = gun_scene.instantiate()
    add_child(gun_instance)
    
    gun_instance.global_position = spawn_position
    _last_gun_spawn = spawn_position
    gun_instance.pickup.connect(_on_gun_pickup)
    gun_instance.call_deferred("apply_impulse", velocity)
    gun_instance.angular_velocity = rotation_force

func _on_gun_pickup(player: Player, gun: Gun):
    GameEvents.gun_picked_up.emit(player)
    player.pickup_gun(gun)
    gun.queue_free()
    
func _on_gun_fire(player: Player, _shot_dir: Vector2 = Vector2.UP, _impact_pos: Vector2 = Vector2.ZERO, _collider = null):
    var player_pos: Vector2 = player.global_position
    var approx_shape = RectangleShape2D.new()
    approx_shape.size = Vector2(24, 14) # TODO: make this dynamic, this is the hardcoded size of the gun rigidbody collision shape.
    var spawn_position := Vector2(150, 150)
    var random_dir := Vector2.DOWN
    for i in 20:
        var offset = player.collision_shape_2d.shape.radius + 60
        random_dir = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
        var candidate_spawn_position = player_pos + (random_dir * offset)
        if (is_spawn_position_available(candidate_spawn_position, approx_shape)):
            spawn_position = candidate_spawn_position
            break
    var launch_force = randf_range(gun_launch_force_min, gun_launch_force_max) * random_dir
    spawn_gun(spawn_position, launch_force, gun_launch_angular_force)

func _on_player_disconnect(_device: int, player: Player):
    if player.can_fire:
        # hacky way to respawn the gun around the disconnected player
        _on_gun_fire(player)

func is_spawn_position_available(
    candidate: Vector2,
    shape: Shape2D
    # collision_mask: int,
    # max_tries := 20
) -> Variant: # returns Vector2 or null
    var space_state := get_world_2d().direct_space_state
    var params := PhysicsShapeQueryParameters2D.new()
    params.shape = shape
    params.transform = Transform2D(0.0, candidate)
    # params.collision_mask = collision_mask
    params.collide_with_areas = false
    params.collide_with_bodies = true

    var hits := space_state.intersect_shape(params, 1)
    if hits.is_empty():
        return true

    return false
