class_name SlotData
extends Resource

@export var item: ItemData
@export var quantity: int = 0

func can_stack_with(other_item: ItemData) -> bool:
	return other_item and item and item.id == other_item.id and quantity < item.max_stack
