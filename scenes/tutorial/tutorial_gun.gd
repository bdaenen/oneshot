@tool
extends Tutorial
@export var gun_manager: GunManager
@export var player_manager: PlayerManager
@onready var ui: CanvasLayer = $nodes/UI
@onready var ui_animation_player: AnimationPlayer = $nodes/UIAnimationPlayer
@onready var nodes: Node2D = $nodes
@onready var player: Player = $nodes/Player
@onready var player_2: Player = $nodes/Player2
@onready var gun_pickup_timer: Timer = $nodes/GunPickupTimer
@onready var gun_spawn_timer: Timer = $nodes/GunSpawnTimer
@onready var label: Label = $nodes/UI/MarginContainer/VBoxContainer/CurrentLabel/Label
@onready var aim_timer: Timer = $nodes/AimTimer
@onready var shoot_timer: Timer = $nodes/ShootTimer
@onready var recoil_timer: Timer = $nodes/RecoilTimer
@onready var dodge_timer: Timer = $nodes/DodgeTimer
@onready var end_timer: Timer = $nodes/EndTimer

func _ready() -> void:
    nodes.hide()
    ui.hide()
    
func start() -> void:
    nodes.show()
    ui.show()
    ui_animation_player.play('fade')
    await get_tree().create_timer(1.5).timeout
    player.show()
    player_2.show()
    await get_tree().create_timer(1.5).timeout
    label.text = "Move using the left stick."
    player.move = Vector2(0.25, 0.25)
    await get_tree().create_timer(3.0).timeout
    player.move = Vector2.ZERO
    label.text = "Be the first one to pick up the gun."
    gun_spawn_timer.timeout.connect(_on_gun_spawn_timer)
    aim_timer.timeout.connect(_on_aim_timer)
    shoot_timer.timeout.connect(_on_shoot_timer)
    recoil_timer.timeout.connect(_on_recoil_timer)
    dodge_timer.timeout.connect(_on_dodge_timer)
    end_timer.timeout.connect(_on_end_timer)
    gun_spawn_timer.start()
    
func _on_gun_spawn_timer():
    var gun_position := Vector2(405, 185)
    gun_manager.spawn_gun(gun_position)
    gun_pickup_timer.start()
    await gun_pickup_timer.timeout
    var tween: Tween = create_tween()
    tween.tween_property(player, "global_position", gun_position, 2.0)
    # hacky way to trigger animations
    player.move.x = 1.0
    await tween.finished
    player.move.x = 0.0
    
    aim_timer.start()
    
func _on_aim_timer():
    label.text = "Use the right stick to aim."
    var tween: Tween = create_tween()
    # tween.set_parallel(true)
    player.aim_raw = Vector2.RIGHT
    tween.set_ease(Tween.EASE_OUT_IN)
    tween.tween_property(player, 'aim_raw', Vector2(1.0, -1.0), .5)
    await tween.finished
    tween.stop()
    await get_tree().create_timer(1.0).timeout
    tween.tween_property(player, 'aim_raw', Vector2(1.0, 1.0), .5)
    tween.play()
    await tween.finished
    shoot_timer.start()

func _on_shoot_timer():
    label.text = "Press R2 to fire!"
    await get_tree().create_timer(1.5).timeout
    player.fire_gun()
    recoil_timer.start()
    
func _on_recoil_timer():
    label.text = "The gun recoils out of your hands after every shot."
    await get_tree().create_timer(5.0).timeout
    label.text = "Watch out for respawning players!"
    player_2 = player_manager._respawn_player(player_2)
    
    # Odds that player 1 can fire here are negligable as they just died.
    if player_2.can_fire == false:
        var gun: Gun = gun_manager.get_child(0)
        if (gun):
            var target_pos: Vector2 = gun.global_position
            var direction = player_2.global_position.direction_to(target_pos)
            player_2.move = direction
            await GameEvents.gun_picked_up
            player_2.move = Vector2.ZERO

    var direction_to_player = player_2.global_position.direction_to(player.global_position)
    var tween: Tween = create_tween()
    tween.set_ease(Tween.EASE_OUT_IN)
    tween.tween_property(player_2, 'aim_raw', direction_to_player, .5)
    await tween.finished
    player_2.fire_gun()
    await get_tree().create_timer(3.0).timeout
    player = player_manager._respawn_player(player)
    dodge_timer.start()

func _on_dodge_timer():
    label.text = "Dodge out of harm's way using L2."
    await get_tree().create_timer(3.0).timeout
    dodge_sequence()
    await get_tree().create_timer(3.0).timeout
    dodge_sequence(true)
    
func _on_end_timer():
    label.text = "First to 5 kills wins. Good luck!"
    
func dodge_sequence(invert_dodge: bool = false):
    var dodge_factor = -1 if invert_dodge else 1
    var firing_player: Player;
    var target_player: Player;
    # gun on floor
    if (player_2.can_fire == false and player.can_fire == false):
        firing_player = player_2
        target_player = player
        var gun: Gun = gun_manager.get_child(0)
        if (!gun):
            gun_manager.spawn_gun(Vector2(150, 150))
            gun = gun_manager.get_child(0)
        var direction_to_gun = player_2.global_position.direction_to(gun.global_position)
        player_2.move = direction_to_gun
        await GameEvents.gun_picked_up
        player_2.move = Vector2.ZERO
    else:
        # gun in posession
        firing_player = player_2 if player_2.can_fire else player
        target_player = player if player_2.can_fire else player_2
    
    var direction_to_player = firing_player.global_position.direction_to(target_player.global_position)
    var tween: Tween = create_tween()
    tween.set_ease(Tween.EASE_OUT_IN)
    tween.tween_property(firing_player, 'aim_raw', direction_to_player + (Vector2(.1, .1) * dodge_factor), .6)
    await tween.finished
    target_player.move = direction_to_player.orthogonal() * dodge_factor
    target_player.aim_raw = direction_to_player.orthogonal() * dodge_factor
    target_player.dodge_queued = true
    await get_tree().create_timer(.25).timeout
    firing_player.fire_gun()
    await get_tree().create_timer(.25).timeout
    target_player.move = Vector2.ZERO
    target_player.dodge_queued = false
    end_timer.start()
