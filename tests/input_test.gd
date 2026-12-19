extends Node
var failures:= 0
func check(condition: bool, message: String) -> void:
	if not condition:
		failures +=1
		
