extends Control
var callouts
@onready var label : Label = $Panel/Label
@onready var orders : Panel = $Orders

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	orders.hide()
	callouts = GrabText.getDictionary("OhzeroCallouts")
	if OhzeroData.tutorial_progress == 0:
		label.text = callouts["first_boot"]
	if OhzeroData.tutorial_progress == 3:
		label.text = callouts["tutorial1"]
	elif OhzeroData.tutorial_progress == 5:
		label.text = callouts["tutorial2"]
	elif OhzeroData.tutorial_progress == 6:
		label.text = callouts["tutorial3"]
		OhzeroData.tutorial_progress = -1
	label.text = callouts["neutral0"]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_ohzero_button_pressed() -> void:
	SceneHandler.changeSceneToFilePath(SceneHandler.OHZERO)


func _on_order_pressed() -> void:
	label.text = callouts["query"]
	orders.show()
