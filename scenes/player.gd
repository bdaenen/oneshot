extends CharacterBody2D

func _physics_process(delta: float) -> void:
    move_and_slide()
    var movement_input := Vector2(Input.get_axis("left", "right"), Input.get_axis("up", "down"))
    velocity = lerp(velocity, movement_input * 300, 1.0)
