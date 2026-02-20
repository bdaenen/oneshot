extends CharacterBody2D
class_name Player
@export var device_id: int = -1
@export var player_slot: int = 1

var move_x := 0.0
var move_y := 0.0
var jump_queued := false

# Tuning
const DEADZONE := 0.2

func handle_input_event(event: InputEvent) -> void:
    # Safety: ignore events not for us (in case you call directly elsewhere)
    var dev := -2
    if event is InputEventJoypadButton:
        dev = (event as InputEventJoypadButton).device
    elif event is InputEventJoypadMotion:
        dev = (event as InputEventJoypadMotion).device
    if dev != device_id:
        return

    # Example mapping: left stick X
    if event is InputEventJoypadMotion:
        var jm := event as InputEventJoypadMotion
        # JOY_AXIS_LEFT_X is a built-in constant in Godot
        print(jm.axis)
        if jm.axis == JOY_AXIS_LEFT_X:
            move_x = _apply_deadzone(jm.axis_value, DEADZONE)
        if jm.axis == JOY_AXIS_LEFT_Y:
            move_y = _apply_deadzone(jm.axis_value, DEADZONE)

    # Example mapping: A button to jump
    if event is InputEventJoypadButton:
        var jb := event as InputEventJoypadButton
        # JOY_BUTTON_A is a built-in constant
        if jb.button_index == JOY_BUTTON_A and jb.pressed:
            jump_queued = true

func _physics_process(_dt: float) -> void:
    # Use move_x, jump_queued to drive movement
    var movement_input := Vector2(move_x, move_y)
    velocity = lerp(velocity, movement_input * 300, 1.0)
    move_and_slide()

func _apply_deadzone(v: float, dz: float) -> float:
    return 0.0 if abs(v) < dz else v


func pickup_gun() -> void:
    print('I HAVE ZE GUN')
