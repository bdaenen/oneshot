extends Node2D

@export var head_animation: String = "default"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    $Head.animation = head_animation
    $AnimationPlayer.play("cheer1", -1, randf_range(0.5, 1.5))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    pass
