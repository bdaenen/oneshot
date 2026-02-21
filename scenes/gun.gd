extends RigidBody2D
class_name Gun

@onready var area_2d: Area2D = $Area2D

signal pickup(player: Player, gun: Gun)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    area_2d.connect("body_entered", _on_body_entered)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
    pass


func _on_body_entered(body: CollisionObject2D) -> void:
    if body is Player and linear_velocity.length() <= 30:
        pickup.emit(body as Player, self)
