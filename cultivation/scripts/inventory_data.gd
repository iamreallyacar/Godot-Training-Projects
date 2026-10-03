class_name InventoryData
extends Resource

signal inventory_updated
signal slot_updated(index: int)
signal active_slot_changed(index: int)

@export var slots: Array[SlotData] = []
var active_slot_index: int = 0

func _init(slot_count: int = 9) -> void:
	if slots.is_empty():
		for i in range(slot_count):
			slots.append(SlotData.new())

func get_slot(index: int) -> SlotData:
	if index >= 0 and index < slots.size():
		return slots[index]
	return null

func get_active_slot() -> SlotData:
	return get_slot(active_slot_index)

func select_slot(index: int) -> void:
	if index >= 0 and index < slots.size():
		active_slot_index = index
		active_slot_changed.emit(active_slot_index)

func add_item(new_item: ItemData, amount: int = 1) -> bool:
	if new_item == null or amount <= 0:
		return false
	
	# 1. Stack into existing slot with same item
	for i in range(slots.size()):
		var slot := slots[i]
		if slot.item and slot.item.id == new_item.id and slot.quantity < slot.item.max_stack:
			var space := slot.item.max_stack - slot.quantity
			var to_add := mini(space, amount)
			slot.quantity += to_add
			amount -= to_add
			slot_updated.emit(i)
			if amount == 0:
				inventory_updated.emit()
				return true

	# 2. Place into first empty slot
	for i in range(slots.size()):
		var slot := slots[i]
		if slot.item == null or slot.quantity <= 0:
			slot.item = new_item
			var to_add := mini(new_item.max_stack, amount)
			slot.quantity = to_add
			amount -= to_add
			slot_updated.emit(i)
			if amount == 0:
				inventory_updated.emit()
				return true

	inventory_updated.emit()
	return amount == 0

func use_active_slot(amount: int = 1) -> bool:
	var slot := get_active_slot()
	if not slot or slot.item == null or slot.quantity < amount:
		return false
	
	slot.quantity -= amount
	if slot.quantity <= 0:
		slot.item = null
		slot.quantity = 0
	
	slot_updated.emit(active_slot_index)
	inventory_updated.emit()
	return true
