@tool
class_name GunSpawnArea
extends Area2D

@export var shape: RectangleShape2D:
    set(value):
        shape = value
        _apply_shape()

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
    _apply_shape()

func _apply_shape() -> void:
    if not is_node_ready():
        return
    collision_shape.shape = shape

func get_random_location() -> Vector2:
    var extents = shape.extents
    return to_global(Vector2(
        randf_range(-extents.x, extents.x),
        randf_range(-extents.y, extents.y)
    ))
