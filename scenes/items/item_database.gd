extends Node

var items : Dictionary[String, ItemData]

func _ready() -> void:
	var directory := DirAccess.open("res://scenes/items/itemdata")
	directory.list_dir_begin()
	
	var filename : String = directory.get_next()
	while filename: 
		var item_name : String = filename.trim_suffix(".tres")
		if not directory.current_is_dir(): #if current is not a directory, then it is a file 
			items.get_or_add(item_name, load("res://scenes/items/itemdata/%s" % filename)) #loads itemdata from directory to array of items 
		filename = directory.get_next() 
	print(items.keys())

func get_item(item_name : String) -> ItemData:
	items.get_or_add(item_name)
	
	return null
