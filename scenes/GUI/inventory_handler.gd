extends Control
class_name InventoryHandler

@export_flags_3d_physics var CollisionMask : int

@export var ItemSlotsCount : int = 12
@export var InventoryGrid : GridContainer
@export var InventorySlotPrefab : PackedScene = preload("res://scenes/GUI/inventory_slot.tscn")
@export var selector : Sprite2D 

static var InventorySlots : Array[InventorySlot] = []

func _ready() -> void:
	EventBus.equip_item.connect(SelectItem.bind())
	EventBus.on_item_picked_up.connect(PickupItem.bind())
	EventBus.use_equipped_item.connect(UseItemAtSlot.bind())
	
	for i in ItemSlotsCount:
		var slot : InventorySlot = InventorySlotPrefab.instantiate() as InventorySlot
		InventoryGrid.add_child(slot)
		slot.InventorySlotID = i
		slot.OnItemDropped.connect(ItemDroppedOnSlot.bind())
		InventorySlots.append(slot)
	
	LimboConsole.register_command(give, "give item", "add item to inventory or drop")
	LimboConsole.add_argument_autocomplete_source("give item", 0,
		func(): return ItemDatabase.items.keys() )

func PickupItem(item : ItemData) -> bool: #handled by signal from interactionArea
	for slot in InventorySlots:
		if(slot.SlotFilled):
			
			if slot.SlotData.Consumable:
				if slot.SlotData == item:
					if slot.stack >= slot.SlotData.max_quantity:
						continue
					slot.addQuantity(1)
					return true
		else:
			slot.FillSlot(item, 1)
			return true

	return false

func UseItemAtSlot(index : int) -> void:
	if index < 0 || index >= InventorySlots.size() || !InventorySlots[index].SlotData: return
	
	var slot : InventorySlot = InventorySlots[index]
	slot.SlotData.use_item(Player.player)
	
	if !InventorySlots[index].SlotData.Consumable: return
	
	if slot.stack > 1:
		slot.decrementQuantity()
		return
	
	slot.deplete_stack()
	selector.hide() 

func ItemDroppedOnSlot(fromSlotID : int, toSlotID : int) -> void: #drop on slot, full or empty
	var toSlotItem : ItemData = InventorySlots[toSlotID].SlotData
	var fromSlotItem : ItemData = InventorySlots[fromSlotID].SlotData
	
	var toSlotStack : int = InventorySlots[toSlotID].stack
	var fromSlotStack : int = InventorySlots[fromSlotID].stack
	
	InventorySlots[toSlotID].FillSlot(fromSlotItem, fromSlotStack)
	InventorySlots[fromSlotID].FillSlot(toSlotItem, toSlotStack)
	selector.hide()

func DropItemInWorld(dat : ItemData) -> void: 
	var item : PackedScene = dat.WorldPrefab 
	var instance : Node = item.instantiate()
	instance.position = Player.player.global_position
	var spawn : Node3D = get_tree().get_first_node_in_group("item_spawn")
	spawn.add_child(instance)
	
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return typeof(data) == TYPE_DICTIONARY and data["Type"] == "Item"

static func CheckForSpace(item : ItemData) -> bool:
	for slot in InventorySlots:
		if(slot.SlotFilled):
			
			if slot.SlotData.Consumable:
				if slot.SlotData == item:
					if slot.stack < slot.SlotData.max_quantity:
						return true
		else:
			return true
	return false
	
func SelectItem(slot : InventorySlot) -> void:
	var selected_index : int = slot.InventorySlotID
	selector.global_position = InventorySlots[selected_index].global_position + Vector2(60, 60)
	selector.show()
	
func give(item_name : String, quantity : int = 1) -> void:
	for i in range(quantity):
		var item : ItemData = ItemDatabase.items[item_name]
		if not PickupItem(item):
			DropItemInWorld(item)
	LimboConsole.info(str(quantity) + " " + item_name + " given.")
		
