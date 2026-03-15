# 物品数据结构
# 使用 Resource 格式，可在 Godot 编辑器中创建物品
class_name ItemData
extends Resource

## 物品ID（唯一标识）
@export var id: String = ""

## 物品名称
@export var item_name: String = ""

## 物品描述
@export var description: String = ""

## 图标路径
@export var icon_path: String = ""

## 物品类型
@export_enum("Material:0", "Weapon:1", "Armor:2", "Consumable:3", "Key:4") var item_type: int = 0

## 稀有度（1-5，5为最高）
@export_range(1, 5) var rarity: int = 1

## 最大堆叠数量
@export var max_stack: int = 99

## 装备属性（仅装备类型生效）
@export var attack_bonus: int = 0
@export var defense_bonus: int = 0
@export var hp_bonus: int = 0

## 是否可使用（消耗品）
@export var usable: bool = false

## 使用效果类型（ consumable:消耗品 key:钥匙）
@export var use_effect_type: String = ""

## 使用效果值
@export var use_effect_value: int = 0

func _init(
	p_id: String = "",
	p_name: String = "",
	p_desc: String = "",
	p_type: int = 0,
	p_rarity: int = 1
):
	id = p_id
	item_name = p_name
	description = p_desc
	item_type = p_type
	rarity = p_rarity

# 获取稀有度颜色
func get_rarity_color() -> Color:
	match rarity:
		1: return Color.WHITE
		2: return Color.GREEN
		3: return Color.BLUE
		4: return Color.PURPLE
		5: return Color.ORANGE
		_: return Color.WHITE

# 是否为装备
func is_equipment() -> bool:
	return item_type == 1 or item_type == 2

# 转换为字典（用于存档）
func to_dict() -> Dictionary:
	return {
		"id": id,
		"item_name": item_name,
		"description": description,
		"icon_path": icon_path,
		"item_type": item_type,
		"rarity": rarity,
		"max_stack": max_stack,
		"attack_bonus": attack_bonus,
		"defense_bonus": defense_bonus,
		"hp_bonus": hp_bonus,
		"usable": usable,
		"use_effect_type": use_effect_type,
		"use_effect_value": use_effect_value
	}

# 从字典创建（用于读档）
static func from_dict(data: Dictionary) -> ItemData:
	var item = ItemData.new()
	item.id = data.get("id", "")
	item.item_name = data.get("item_name", "")
	item.description = data.get("description", "")
	item.icon_path = data.get("icon_path", "")
	item.item_type = data.get("item_type", 0)
	item.rarity = data.get("rarity", 1)
	item.max_stack = data.get("max_stack", 99)
	item.attack_bonus = data.get("attack_bonus", 0)
	item.defense_bonus = data.get("defense_bonus", 0)
	item.hp_bonus = data.get("hp_bonus", 0)
	item.usable = data.get("usable", false)
	item.use_effect_type = data.get("use_effect_type", "")
	item.use_effect_value = data.get("use_effect_value", 0)
	return item
