extends Node
class_name OhzeroCalloutsEN
@export var dialogue_sections : Dictionary

func get_dialogue():
	dialogue_sections["first_boot"] = "Over here manager! Click the button to the left of this text to get started!"
	dialogue_sections["tutorial1"] = "Use the mouse wheel or arrow keys to move the camera up and down. Find and click the buy button."
	dialogue_sections["tutorial2"] = "You just got your first module! Click the fuel button to gain fuel. You can buy another when you get 50."
	dialogue_sections["tutorial3"] = "If you need more info on how a module works click on me again, I'll give you some vital unskippable info!"
	dialogue_sections["boot"] = "Systems recovered. Let's get rebuilding!"
	dialogue_sections["neutral0"] = "It's a new day!"
	dialogue_sections["neutral1"] = "Fuel gathering is going smoothly"
	dialogue_sections["neutral2"] = "Launch preparations are going smoothly"
	dialogue_sections["warning0"] = "Hostiles on the lower deck."
	dialogue_sections["warning1"] = "Sounds like 02 isn't doing its job."
	dialogue_sections["warning2"] = "Don't feel bad, a crash doesn't mean much in the grand scheme of things."
	for i in BaseData.MAX_MOD_COUNT:
		dialogue_sections["broken" + str(i)] = "Module " + str(i) + " has been damaged!"
	dialogue_sections["query"] = "Yes Manager?"
	dialogue_sections["automate"] = "Directing available agents to operate modules."
	dialogue_sections["repair"] = "Repairing damaged modules."
	dialogue_sections["stop"] = "Stopping operations"
	return dialogue_sections
