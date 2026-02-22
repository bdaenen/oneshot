extends TextureProgressBar

@export var dodge_timer: Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
    if dodge_timer.is_stopped():
        visible = false
    else:
        visible = true
        var progress_percent = (1.0 - (dodge_timer.time_left / dodge_timer.wait_time)) * 100.0
        self.value = progress_percent
