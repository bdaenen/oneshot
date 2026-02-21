extends Node

signal gun_fired(player: Player, shot_dir: Vector2, impact_pos: Vector2, impact_strength: float)

signal player_hit(player_firing: Player, player_hit: Player, impact_pos: Vector2)
