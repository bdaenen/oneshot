extends Node2D

var DEFAULT_MUSIC_VOLUME = -20
var OFF_MUSIC_VOLUME = -100
var MUSIC_TRANSITION_DURATION = 0.1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    GameEvents.gun_fired.connect(func(_player, _shot_dir, impact_pos, collider): play_gun_fired_sound(_player.global_position, impact_pos, collider))
    GameEvents.gun_picked_up.connect(func(_player): play_gun_picked_up_sound(_player))
    GameEvents.dodge_performed.connect(func(_player): play_dodge_sound(_player))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
    pass
    
func _play_sound_with_random_pitch(sound: AudioStreamPlayer, distance: float):
    sound.pitch_scale = randf_range(0.8, 1.2)
    sound.volume_db = -distance / 128
    sound.play(0.0)

func play_gun_fired_sound(player_pos: Vector2, impact_pos: Vector2, collider):
    var gunshot_sound = null
    if collider is Player:
        gunshot_sound = $HeavyGunshot
    else:
        gunshot_sound = $NormalGunshot
    _play_sound_with_random_pitch(gunshot_sound, 0.0)  # Gunshots always sound close
    
    # Since we raycast the impact sound is immediate. We could attach this to the player_hit event instead and make a separate wall_hit event
    play_bullet_impact_sound(player_pos, impact_pos, collider)
    
    # Hack: deactivate metal
    deactivate_metal()

func play_bullet_impact_sound(player_pos: Vector2, impact_pos: Vector2, collider):
    var impact_distance = (player_pos - impact_pos).length()
    
    var impact_sound = null
    if collider is Player:
        impact_sound = $FleshImpact
        impact_distance = 0.0
    else:
        impact_sound = $WallImpact
        
    _play_sound_with_random_pitch(impact_sound, impact_distance)
    
func play_gun_picked_up_sound(player):
    $GunPickup.play(0.0)
    activate_metal()

func activate_metal():
    var tween = create_tween()
    tween.tween_property($OSTMetal, "volume_db", DEFAULT_MUSIC_VOLUME, MUSIC_TRANSITION_DURATION)
    tween.tween_property($OSTChip, "volume_db", OFF_MUSIC_VOLUME, MUSIC_TRANSITION_DURATION)
    #$OSTMetal.volume_db = DEFAULT_MUSIC_VOLUME
    #$OSTChip.volume_db = -180
    
func deactivate_metal():
    var tween = create_tween()
    tween.tween_property($OSTMetal, "volume_db", OFF_MUSIC_VOLUME, MUSIC_TRANSITION_DURATION)
    tween.tween_property($OSTChip, "volume_db", DEFAULT_MUSIC_VOLUME, MUSIC_TRANSITION_DURATION)
        
func play_dodge_sound(player):
    $Dodge.play(0.0)
