extends Area3D

var ItemTypes : Dictionary[String,ItemData] = ItemDatabase.items

var NearbyBodies : Array[InteractibleItem]
var inventory_handler: InventoryHandler
	
func _input(event : InputEvent) -> void:
	if(event.is_action_pressed("interact") && !Player.player.using_pda):
		PickupNearestItem()
		
func PickupNearestItem() -> void:
	var nearestItem : InteractibleItem = null
	var nearestItemDistance : float = INF
	
	for item in NearbyBodies:
		if(item.global_position.distance_to(global_position) < nearestItemDistance):
			nearestItemDistance = item.global_position.distance_to(global_position)
			nearestItem = item
	
	if (nearestItem != null):
		AudioManager.play_audio(SoundEffect.SOUND_EFFECT_TYPE.ITEM_PICKUP)
		
		var itemPrefab := nearestItem.scene_file_path
		for key : String in ItemTypes.keys():
			if(ItemTypes[key].WorldPrefab != null and ItemTypes[key].WorldPrefab.resource_path == itemPrefab):
				if not InventoryHandler.CheckForSpace(ItemTypes[key]):
					return 
				
				print("Picked up Item: " + ItemTypes[key].ItemName) 
				match ItemTypes[key].Type: #add to artifacts 
					ItemData.ITEM_TYPE.ARTIFACT:
						EventBus.on_upgrade_picked_up.emit(ItemTypes[key])
					ItemData.ITEM_TYPE.INSTANT_TRIGGER:
						ItemTypes[key].use_item(Player.player)
					ItemData.ITEM_TYPE.INVENTORY:
						EventBus.on_item_picked_up.emit(ItemTypes[key]) #add to inventory 
		nearestItem.queue_free()
		NearbyBodies.remove_at(NearbyBodies.find(nearestItem))
		
func OnOnjectEnteredArea(body: Node3D) -> void:
	if(body is InteractibleItem):
		body.GainFocus()
		NearbyBodies.append(body)

func OnObjectExitedArea(body: Node3D) -> void:
	if(body is InteractibleItem and NearbyBodies.has(body)):
		body.LoseFocus()
		NearbyBodies.remove_at(NearbyBodies.find(body))
