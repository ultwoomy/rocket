extends Control
class_name InteriorRoom


#@ Constants
const PIXEL_SIZE_DIFFERENCE: float = 60  #  The size of an interior room is 60 pixels smaller for both x & y than the size of a module.
const TOP_MIDDLE_SIDE: Vector2 = Vector2(180.0, 0.0)
const BOTTOM_MIDDLE_SIDE: Vector2 = Vector2(180.0, 300.0)
const LEFT_MIDDLE_SIDE: Vector2 = Vector2(0.0, 150.0)
const RIGHT_MIDDLE_SIDE: Vector2 = Vector2(360.0, 150.0)

const FLOOR_PIECE_ENDS_SIZE: Vector2 = Vector2(64.0, 64.0)  # The size of the Left/Right end pieces of the floor

#@ Public Variables
var interior_room_data: InteriorRoomData
var occupying_units: Array[Unit] = []


#@ Onready Variables
@onready var room_panel: Panel = $RoomPanel
@onready var floor: Control = $RoomPanel/Floor
@onready var units_container: Control = $UnitsContainer
# NOTE - TEMPORARY
@onready var clerk_button: Button = $ClerkButton
@onready var agent_button: Button = $AgentButton


#@ Virtual Methods
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.respawn_units()
	self.set_button_visibility(false)  # Hides buttons by default.
	
	# Signals.
	# NOTE - TEMPORARY
	clerk_button.pressed.connect(buy_unit.bind(Purchasable.CLERK))
	agent_button.pressed.connect(buy_unit.bind(Purchasable.AGENT))
	CameraManager.unfocused.connect(set_button_visibility.bind(false))  # Hides button when unfocused.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and CameraManager.state is UnfocusCS:
			# Zoom in on this Control node.
			var half_size: Vector2 = self.size / 2.0
			CameraManager.focus_on_control_node(self, half_size)
			
			# Show buttons.
			var is_focused: bool = CameraManager.state is FocusCS
			self.set_button_visibility(is_focused)  # NOTE: This only triggers when clicked on! 


#@ Public Methods
## Removes any units that are already in the room and spawns new units using interior_room_data.
func respawn_units() -> void:
	if !interior_room_data:
		printerr("ERROR: No data given to interior room!")
		return
	
	# Remove any previous units.
	if occupying_units:
		for unit in occupying_units:
			unit.queue_free()
	occupying_units = []
	
	# Get units and spawn them into the scene.
	occupying_units = self._get_units()
	for unit in occupying_units:
		self._set_random_unit_position(unit)
		units_container.add_child(unit)


# TODO: Move these temporary functions elsewhere!
enum Purchasable {
	CLERK,
	AGENT,
}
func buy_unit(unit: Purchasable) -> void:
	match unit:
		Purchasable.CLERK:
			if interior_room_data.clerks.size() < interior_room_data.MAX_CLERKS:
				var new_clerk: UnitData = UnitManager.add_new_clerk(interior_room_data)
				interior_room_data.clerks.append(new_clerk)
				respawn_units()
		Purchasable.AGENT:
			if interior_room_data.agents.size() < interior_room_data.MAX_AGENTS:
				var new_agent: AgentData = UnitManager.add_new_agent(interior_room_data)
				interior_room_data.agents.append(new_agent)
				respawn_units()
		_:
			printerr("ERROR: Unable to buy an item! Is the call method correct?")
			return


func set_button_visibility(boolean: bool) -> void:
	clerk_button.visible = boolean
	agent_button.visible = boolean


#@ Private Methods
func _get_units() -> Array[Unit]:
	if !interior_room_data:
		printerr("ERROR: Unable to get data for interior room! Can't get any units!")
		return []
	
	const UNIT_REFERENCE: PackedScene = preload("res://Scenes/Unit/Unit.tscn")
	var units: Array[Unit] = []
	for clerk_data in interior_room_data.clerks:
		units.append(UnitManager.get_clerk_unit(clerk_data))
	for agent_data in interior_room_data.agents:
		units.append(UnitManager.get_agent_unit(agent_data))
	return units


func _set_random_unit_position(unit: Unit) -> void:
	## TODO- L.B: Does this make sense? I think this is a placeholder. The value is 32/2.0 = 16.0
	##  The end pieces' size is 64x64! With the top stopping at 64 (top-right x val) and the bottom stopping at 0 (bot-left x val)!
	var unit_width_half: float = unit.width / 2.0
	
	var min_x: float = room_panel.position.x + floor.position.x + unit_width_half
	var min_y: float = room_panel.position.y + floor.position.y
	var max_x: float = room_panel.position.x + floor.position.x + floor.size.x - unit_width_half
	var max_y: float = room_panel.position.y + floor.position.y + floor.size.y
	
	# Change the min/max range of X based on Y since the "top" edge of the room is shorter 
	var random_y: float = randf_range(min_y, max_y)
	var y_difference: float = max_y - random_y  # The side pieces' size are equal in width/height.
	var random_x: float = randf_range(min_x + y_difference, max_x - y_difference)
	unit.position = Vector2(random_x, random_y)


## Returns a random position that is within the area of the floor.
## A unit_width_half may be provided to prevent a unit's sprite from horizontally leaving the floor area. It is assumed that the Unit object's origin is in the bottom-center of the sprite.
## (???) If no position can be found with the provided unit_width_half, the center position of the floor area will be returned instead.
func _get_random_floor_position(unit_width_half: float = 0.0) -> Vector2:
	const MARGIN: float = 1.0  # Added space to avoid getting a position at the very edge of the room.
	var offset_x: float = room_panel.position.x + floor.position.x  # The offset is to get the same origin position of the Floor node
	var offset_y: float = room_panel.position.y + floor.position.y
	
	## The floor area is a trapezoid, so the top edge is shorter than the bottom edge.
	## Therefore, check for y-pos first since x-pos within the floor area is dependent on its value.
	var top_edge: float = offset_y + MARGIN
	var bottom_edge: float = offset_y + floor.size.y - MARGIN
	var random_y: float = randf_range(top_edge, bottom_edge)  # NOTE: The top edge has a y-value that is SMALLER than the bottom edge.
	
	## 
	var slope: float = floor.size.x / floor.size.y  # If y is smaller, then it is more steep. If x is bigger, then it is more gradual.
	var distance_from_random_y_to_bottom_edge: float = bottom_edge - random_y  # Bottom edge over top edge since bottom edge has the bigger value
	var inset_x: float = distance_from_random_y_to_bottom_edge * slope
	
	var left_edge_at_random_y: float = offset_x + MARGIN + inset_x + unit_width_half
	var right_edge_at_random_y: float = offset_x + floor.size.x + MARGIN - inset_x - unit_width_half
	var random_x: float = randf_range(left_edge_at_random_y, right_edge_at_random_y)
	
	return Vector2(random_x, random_y)
