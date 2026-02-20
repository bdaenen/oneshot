extends Node2D

@export var gun_scene: PackedScene
@export var spawn_width: float = 800.0
@export var spawn_height: float = 600.0

var rng := RandomNumberGenerator.new()

func _ready():
	rng.randomize()
	spawn_gun()

func spawn_gun():
	if gun_scene == null:
		push_error("Gun scene not assigned!")
		return

	var gun_instance = gun_scene.instantiate()
	add_child(gun_instance)

	var random_x = rng.randf_range(0.0, spawn_width)
	var random_y = rng.randf_range(0.0, spawn_height)

	gun_instance.position = Vector2(random_x, random_y)
