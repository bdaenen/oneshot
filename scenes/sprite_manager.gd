extends Node2D

@onready var body: Sprite2D = $Body
@onready var head: AnimatedSprite2D = $Head
@onready var foot_left: Sprite2D = $Feet/FootLeft
@onready var foot_right: Sprite2D = $Feet/FootRight

var flip_h : bool = false :
    get: return body.flip_h
    set(val): 
        body.flip_h = val
        head.flip_h = val
        foot_left.flip_h = val
        foot_right.flip_h = val
