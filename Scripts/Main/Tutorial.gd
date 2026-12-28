extends Control


#@ Onready Variables
@onready var red_arrow : TextureRect = $RedArrow
@onready var click_here : Label = $Label


#@ Virtual Methods
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if OhzeroData.tutorial_progress == 3:
		red_arrow.position = Vector2(800,125)
	elif OhzeroData.tutorial_progress == 4:
		OhzeroData.tutorial_progress = 5
		red_arrow.hide()
		click_here.hide()
	elif OhzeroData.tutorial_progress == 6:
		red_arrow.hide()
		click_here.hide()
	else:
		red_arrow.hide()
		click_here.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
