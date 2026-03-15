extends Resource
class_name PlayerData

# 玩家数据资源
@export var player_name: String = "玩家"
@export var job_class: int = 0  # JobClass枚举
@export var level: int = 1

# 基础属性
@export var max_health: int = 100
@export var current_health: int = 100
@export var attack: int = 10
@export var defense: int = 5
@export var crit_rate: float = 0.1  # 暴击率 0-1

# 装备槽位
@export var weapon: EquipmentData = null
@export var armor: EquipmentData = null

# 背包
@export var backpack: Array[EquipmentData] = []
@export var backpack_size: int = 20

# 经济
@export var gold: int = 0  # 局内金币

func _init() -> void:
	backpack = []

# 恢复满血
func full_heal() -> void:
	current_health = max_health

# 使用金币
func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		return true
	return false

# 获取总攻击力（基础+装备）
func get_total_attack() -> int:
	var total = attack
	if weapon and weapon.equipment_type == EquipmentType.WEAPON:
		total += weapon.stat_bonus
	if weapon and weapon.equipment_type == EquipmentType.SPECIAL:
		total += weapon.stat_bonus
	return total

# 获取总护甲（基础+装备）
func get_total_defense() -> int:
	var total = defense
	if armor and armor.equipment_type == EquipmentType.ARMOR:
		total += armor.stat_bonus
	return total

# 获取总暴击率
func get_total_crit_rate() -> float:
	var rate = crit_rate
	if weapon and weapon.equipment_type == EquipmentType.SPECIAL:
		rate += weapon.crit_bonus
	return min(rate, 1.0)  # 最多100%

# 添加装备到背包
func add_equipment(eq: EquipmentData) -> bool:
	if backpack.size() < backpack_size:
		backpack.append(eq)
		return true
	return false

# 从背包移除装备
func remove_equipment(eq: EquipmentData) -> bool:
	var idx = backpack.find(eq)
	if idx >= 0:
		backpack.remove_at(idx)
		return true
	return false

# 装备武器/护甲
func equip_item(eq: EquipmentData) -> bool:
	match eq.equipment_type:
		EquipmentType.WEAPON:
			if weapon:
				add_equipment(weapon)
			weapon = eq
			remove_equipment(eq)
			return true
		EquipmentType.ARMOR:
			if armor:
				add_equipment(armor)
			armor = eq
			remove_equipment(eq)
			return true
	return false
