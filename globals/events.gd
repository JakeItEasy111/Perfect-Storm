extends Node

#events
@warning_ignore_start("unused_signal")
signal event_triggered(event : EventContext) 
signal on_item_picked_up(item : ItemData)
signal on_upgrade_picked_up(item : ItemData)
signal on_upgrade_removed(item : ItemData)
signal on_pickup(item : ItemData)

signal equip_item(slot : InventorySlot)
signal use_equipped_item(slot : InventorySlot)
signal item_used(item : ItemData)
signal action_timer_begin(action_time : float)
signal action_timer_end(action_time : float)
signal action_timer_complete()

#SUBJECT TO CHANGE
signal status_applied(status : StatusEffect)
signal effects_applied(target : Node, ItemEffects : Array[Effect])
signal effects_removed(target : Node, ItemEffects : Array[Effect])
