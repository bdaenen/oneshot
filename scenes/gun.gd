extends RigidBody2D
class_name Gun

@onready var area_2d: Area2D = $Area2D
# Timer used for when the gun gets stuck in a body, or offscreen.
@onready var bad_collision_respawn_timer: Timer = $BadCollisionRespawnTimer
@onready var area_activation_delay_timer: Timer = $AreaActivationDelayTimer

signal pickup(player: Player, gun: Gun)
var screen_bounds: Vector2 = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    area_2d.connect("body_entered", _on_body_entered)
    area_2d.monitoring = false
    area_activation_delay_timer.timeout.connect(func():area_2d.monitoring = true)
    area_activation_delay_timer.start()
    bad_collision_respawn_timer.timeout.connect(_on_bad_collision_timeout)
    var width = ProjectSettings.get_setting("display/window/size/viewport_width")
    var height = ProjectSettings.get_setting("display/window/size/viewport_height")
    screen_bounds = Vector2(width, height)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
    # make sure we never go out of bounds.
    if global_position.x < 0 || global_position.y < 0 || global_position.x > screen_bounds.x || global_position.y > screen_bounds.y:
        if bad_collision_respawn_timer.is_stopped():
            bad_collision_respawn_timer.start(3.0)
    elif not bad_collision_respawn_timer.is_stopped():
        bad_collision_respawn_timer.stop()

func _on_body_entered(body: CollisionObject2D) -> void:
    # TODO: readd mechanic preventing gun pickup?
    #if body is Player and linear_velocity.length() <= 50:
    pickup.emit(body as Player, self)

func _on_rigid_body_entered(_body: Node) -> void:
    if bad_collision_respawn_timer.is_stopped():
        bad_collision_respawn_timer.start(3.0)

func _on_rigid_body_exited(_body: Node) -> void:
    if not bad_collision_respawn_timer.is_stopped():    
        bad_collision_respawn_timer.stop()

# hail-mary for if things do go wrong. Move gun to a safe location.
func _on_bad_collision_timeout():    
    global_position = Vector2(150, 150)
