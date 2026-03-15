## 背包UI
## InventoryUI - 背包界面管理

extends Control
class_name InventoryUI

## 信号
signal item_selected(item: ItemData)
signal item_used(item: ItemData)
signal equipment_changed()

## UI元素
@onready var inventory_grid: GridContainer = $Panel/InventoryGrid
@onready var item_detail_panel: Panel = $ItemDetailPanel
@onready var item_name_label: Label = $ItemDetailPanel/ItemName
@onready var item_desc_label: Label = $ItemDetailPanel/ItemDesc
@onready var use_button: Button = $ItemDetailPanel/UseButton
@onready var equip_button: Button = $ItemDetailPanel/EquipButton

## 背包数据
var inventory_manager: InventoryManager = null
var selected_item: ItemData = null
var item_buttons: Array[Button] = []

## 背包容量
const INVENTORY_SLOTS: int = 20

func _ready() -> void:
	# 初始化背包网格
	_init_inventory_grid()
	
	# 连接按钮
	use_button.pressed.connect(_on_use_pressed)
	equip_button.pressed.connect(_on_equip_pressed)
	
	# 初始隐藏详情面板
	item_detail_panel.visible = false

func _init_inventory_grid() -> void:
	inventory_grid.columns = 5
	
	for i in range(INVENTORY_SLOTS):
		var button = Button.new()
		button.custom_minimum_size = Vector2(64, 64)
		button.text = ""
		button.pressed.connect(_on_slot_pressed.bind(i))
		inventory_grid.add_child(button)
		item_buttons.append(button)

## 设置背包管理器
func set_inventory_manager(inv_mgr: InventoryManager) -> void:
	inventory_manager = inv_mgr
	inventory_manager.inventory_changed.connect(_update_display)

## 更新显示
func _update_display() -> void:
	if inventory_manager == null:
		return
	
	var items = inventory_manager.get_all_items()
	
	for i in range(item_buttons.size()):
		if i < items.size():
			var item = items[i]
			item_buttons[i].text = item.item_name
			item_buttons[i].disabled = false
		else:
			item_buttons[i].text = ""
			item_buttons[i].disabled = true

## 槽位点击
func _on_slot_pressed(slot_index: int) -> void:
	if inventory_manager == null:
		return
	
	var items = inventory_manager.get_all_items()
	
	if slot_index < items.size():
		selected_item = items[slot_index]
		_show_item_detail(selected_item)
	else:
		selected_item = null
		item_detail_panel.visible = false

## 显示物品详情
func _show_item_detail(item: ItemData) -> void:
	item_detail_panel.visible = true
	item_name_label.text = item.item_name
	item_desc_label.text = item.description
	
	# 根据物品类型显示/隐藏按钮
	use_button.visible = item.item_type == ItemData.ItemType.CONSUMABLE
	equip_button.visible = item.item_type == ItemData.ItemType.EQUIPMENT

## 使用物品
func _on_use_pressed() -> void:
	if selected_item and inventory_manager:
		inventory_manager.use_item(selected_item)
		selected_item = null
		item_detail_panel.visible = false

## 装备物品
func _on_equip_pressed() -> void:
	if selected_item and inventory_manager:
		inventory_manager.equip_item(selected_item)
		equipment_changed.emit()
		_update_display()
