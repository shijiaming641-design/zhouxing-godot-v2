## 背包管理器
## InventoryManager - 管理玩家物品

extends Node
class_name InventoryManager

## 信号
signal inventory_changed()
signal item_added(item: ItemData)
signal item_removed(item: ItemData)
signal equipment_changed(slot: int, item: ItemData)

## 背包容量
const DEFAULT_SIZE: int = 20

## 物品槽位
var inventory: Array[ItemData] = []
var inventory_size: int = DEFAULT_SIZE

## 装备槽位
enum EquipmentSlot {
	WEAPON,
	ARMOR,
	ACCESSORY
}

var equipment: Dictionary = {
	EquipmentSlot.WEAPON: null,
	EquipmentSlot.ARMOR: null,
	EquipmentSlot.ACCESSORY: null
}

func _ready() -> void:
	inventory.clear()

## 添加物品
func add_item(item: ItemData) -> bool:
	if inventory.size() < inventory_size:
		inventory.append(item)
		item_added.emit(item)
		inventory_changed.emit()
		return true
	return false

## 移除物品
func remove_item(item: ItemData) -> bool:
	var index = inventory.find(item)
	if index >= 0:
		inventory.remove_at(index)
		item_removed.emit(item)
		inventory_changed.emit()
		return true
	return false

## 使用物品
func use_item(item: ItemData) -> bool:
	if item.item_type == ItemData.ItemType.CONSUMABLE:
		# 消耗品使用后移除
		remove_item(item)
		return true
	return false

## 装备物品
func equip_item(item: ItemData) -> bool:
	if item.item_type != ItemData.ItemType.EQUIPMENT:
		return false
	
	var slot = _get_equipment_slot(item)
	if slot == -1:
		return false
	
	# 卸下当前装备
	var current = equipment[slot]
	if current:
		add_item(current)
	
	# 装备新物品
	equipment[slot] = item
	remove_item(item)
	equipment_changed.emit(slot, item)
	inventory_changed.emit()
	return true

## 卸下装备
func unequip_item(slot: EquipmentSlot) -> bool:
	var item = equipment[slot]
	if item:
		if add_item(item):
			equipment[slot] = null
			equipment_changed.emit(slot, null)
			inventory_changed.emit()
			return true
	return false

## 获取装备槽位
func _get_equipment_slot(item: ItemData) -> int:
	match item.equipment_type:
		ItemData.EquipmentType.WEAPON:
			return EquipmentSlot.WEAPON
		ItemData.EquipmentType.ARMOR:
			return EquipmentSlot.ARMOR
		ItemData.EquipmentType.ACCESSORY:
			return EquipmentSlot.ACCESSORY
	return -1

## 获取所有物品
func get_all_items() -> Array[ItemData]:
	return inventory

## 获取装备
func get_equipment(slot: EquipmentSlot) -> ItemData:
	return equipment.get(slot)

## 获取所有装备
func get_all_equipment() -> Dictionary:
	return equipment

## 获取背包容量
func get_size() -> int:
	return inventory_size

## 设置背包容量
func set_size(new_size: int) -> void:
	inventory_size = max(new_size, inventory.size())
