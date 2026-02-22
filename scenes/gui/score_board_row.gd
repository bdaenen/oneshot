extends Control
class_name ScoreBoardRow

@onready var name_label: Label = $HBoxContainer/NameLabel
@onready var score_label: Label = $HBoxContainer/ScoreLabel
var associated_device: int = -1
