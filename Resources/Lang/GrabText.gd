extends Node

var lang = "EN"

func getDictionary(input):
	if input == "OhzeroCallouts":
		if lang == "EN":
			return OhzeroCalloutsEN.new().get_dialogue()
		
