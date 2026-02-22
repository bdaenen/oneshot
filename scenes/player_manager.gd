extends Node2D
class_name PlayerManager 

@export var player_scene: PackedScene
@export var idle_wait_time: float = 60.0
@export var force_message: bool = false
@export var max_players := 4

@onready var idle_timer: Timer = $IdleTimer

@onready var player_join_message: PlayerJoinMessage = $PlayerJoinMessage

# device_id -> player instance
var device_to_player: Dictionary = {}
# device_id -> slot index (1..max_players), optional
# var device_to_slot: Dictionary = {}

var num_connected_controllers := 0

func _ready() -> void:
    Input.joy_connection_changed.connect(_on_joy_connection_changed)
    GameEvents.player_hit.connect(_on_player_hit)
    
    # this does not really belong here, but it's the only reliable place where we can cheaply check input.
    idle_timer.timeout.connect(_on_idle)
    idle_timer.wait_time = idle_wait_time
    idle_timer.start()
    
func _process(_delta: float) -> void:
    # print(idle_timer.time_left)
    var player_count := len(device_to_player.keys())
    if player_count == 0 or player_count < num_connected_controllers:
        player_join_message.display(true)
    else:
        player_join_message.display(force_message)

func _on_joy_connection_changed(device: int, connected: bool) -> void:
    if connected:
        num_connected_controllers += 1
    else:
        num_connected_controllers -= 1;

        # Disconnected
        if device_to_player.has(device):
            var p: Player = device_to_player[device]
            GameEvents.player_disconnect.emit(device, p)
            p.queue_free()
            device_to_player.erase(device)
            DeviceSlotMap.device_to_slot.erase(device)

func _is_intentional_joypad_event(event) -> bool:
    if (event is InputEventJoypadMotion) or (event is InputEventJoypadButton):
        if event is InputEventJoypadMotion:
            var motion_event = event as InputEventJoypadMotion
            if motion_event.axis_value >= 0.1:
                return true
        else:
            return true
    return false

func _input(event: InputEvent) -> void:
    if _is_intentional_joypad_event(event):
        idle_timer.start()
    
    # Join on any button press from an unassigned device.
    if event is InputEventJoypadButton:
        var jb := event as InputEventJoypadButton
        if jb.pressed:
            if not device_to_player.has(jb.device):
                var joined_successfully: bool = _try_join(jb.device)
                if (joined_successfully):
                    GameEvents.player_connect.emit(jb.device, device_to_player.get(jb.device))
                # swallow event so UI doesn't also react
                get_viewport().set_input_as_handled()
                return

    # Forward any controller event to the owning player
    var dev = _event_device(event)
    if dev != null and device_to_player.has(dev):
        var p = device_to_player[dev]
        # Call a method on the player to consume the event
        p.handle_input_event(event)
        get_viewport().set_input_as_handled()

func _event_device(event: InputEvent) -> Variant:
    if event is InputEventJoypadButton:
        return (event as InputEventJoypadButton).device
    if event is InputEventJoypadMotion:
        return (event as InputEventJoypadMotion).device
    return null

func _try_join(device: int) -> bool:
    if device_to_player.size() >= max_players:
        return false
    
    var slot : int = DeviceSlotMap.device_to_slot.get(device) if DeviceSlotMap.device_to_slot.has(device) else _get_next_free_slot()
    if slot == -1:
        return false

    _spawn_player(device, slot)
    
    return true

func _spawn_player(device_id: int, player_slot: int) -> Player:
    var p: Player = player_scene.instantiate()
    p.device_id = device_id
    p.player_slot = player_slot
    p.global_position = Vector2(-99999, -99999)
    add_child(p)
    p.hide()
    
    var spawn_position: Vector2 = _find_spawn_position(p.collision_shape_2d.shape)
    p.global_position = spawn_position
    p.show()
    
    device_to_player[device_id] = p
    DeviceSlotMap.device_to_slot[device_id] = player_slot
    p.respawn_timer.timeout.connect(_respawn_player.bind(p))
    return p

func _get_next_free_slot() -> int:
    var used := {}
    for s in DeviceSlotMap.device_to_slot.values():
        used[s] = true
    for i in range(1, max_players + 1):
        if not used.has(i):
            return i
    return -1

# signal player_hit(player_firing: Player, player_hit: Player, impact_pos: Vector2)
func _on_player_hit(_player_firing: Player, player_hit: Player, _impact_pos: Vector2) -> void:
    player_hit.kill()
    player_hit.respawn_timer.start()

func get_player_count() -> int:
    return device_to_player.size()

func _find_spawn_position(shape: Shape2D, tries: int = 20) -> Vector2:
    var min_coord_x: float = 0.0
    var min_coord_y: float = 0.0
    var max_coord_x: float = ProjectSettings.get_setting("display/window/size/viewport_width")
    var max_coord_y: float = ProjectSettings.get_setting("display/window/size/viewport_height")
    
    # Safe fallback
    var validated_position := Vector2(200, 200)
    for i in range(tries):
        var candidate: Vector2 = Vector2(randf_range(min_coord_x, max_coord_x), randf_range(min_coord_y, max_coord_y))
        if _is_spawn_position_available(candidate, shape):
            validated_position = candidate
            break
    
    return validated_position
    

func _is_spawn_position_available(
    candidate: Vector2,
    shape: Shape2D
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


func _respawn_player(player: Player) -> Player:
    player.queue_free()
    return _spawn_player(player.device_id, player.player_slot)

func _on_idle():
    GameEvents.game_idle.emit()
