extends Node2D
class_name PlayerManager 

@export var player_scene: PackedScene
@export var max_players := 4
@onready var player_join_message: PlayerJoinMessage = $PlayerJoinMessage

# device_id -> player instance
var device_to_player: Dictionary = {}
# device_id -> slot index (1..max_players), optional
var device_to_slot: Dictionary = {}
var num_connected_controllers = 0

func _ready() -> void:
    Input.joy_connection_changed.connect(_on_joy_connection_changed)
    GameEvents.player_hit.connect(_on_player_hit)
    
func _process(_delta: float) -> void:
    if len(device_to_player.keys()) < num_connected_controllers:
        player_join_message.display(true)
    else:
        player_join_message.display(false)

func _on_joy_connection_changed(device: int, connected: bool) -> void:
    if connected:
        num_connected_controllers += 1
    else:
        num_connected_controllers -= 1;
        
        # Disconnected
        if device_to_player.has(device):
            var p: Node = device_to_player[device]
            p.queue_free()
            device_to_player.erase(device)
            device_to_slot.erase(device)

func _input(event: InputEvent) -> void:
    # Join on any button press from an unassigned device.
    if event is InputEventJoypadButton:
        var jb := event as InputEventJoypadButton
        if jb.pressed:
            if not device_to_player.has(jb.device):
                var joined_successfully: bool = _try_join(jb.device)
                if (joined_successfully):
                    GameEvents.player_connect.emit(jb.device, device_to_player.get(jb.device))
                # swallow so UI doesn't also react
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

    var slot := _next_free_slot()
    if slot == -1:
        return false

    var p = player_scene.instantiate()
    # Give the player its device id (and maybe a color/slot index)
    p.device_id = device
    p.player_slot = slot
    p.global_position = Vector2(200, 200)

    add_child(p)

    device_to_player[device] = p
    device_to_slot[device] = slot
    return true

func _next_free_slot() -> int:
    var used := {}
    for s in device_to_slot.values():
        used[s] = true
    for i in range(1, max_players + 1):
        if not used.has(i):
            return i
    return -1

# signal player_hit(player_firing: Player, player_hit: Player, impact_pos: Vector2)
func _on_player_hit(player_firing: Player, player_hit: Player, _impact_pos: Vector2) -> void:
    player_hit.kill()

func get_player_count() -> int:
    return device_to_player.size()

func get_player_alive_count() -> int:
    var count = 0
    for player in device_to_player.values():
        if player.is_alive == true:
            count += 1
    return count
