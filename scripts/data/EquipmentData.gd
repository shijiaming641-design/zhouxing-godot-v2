extends Resource
class_name EquipmentData

# 装备数据资源
@export var equipment_name: String = "装备"
@export var equipment_type: int = EquipmentType.WEAPON  # EquipmentType枚举
@export var quality: int = EquipmentQuality.COMMON  # EquipmentQuality枚举

# 属性加成
@export var stat_bonus: int = 0
@export var crit_bonus: float = 0.0
@export var health_bonus: int = 0

# 描述
@export var description: String = ""

# 价格
@export var price: int = 10

# 品质颜色
static func get_quality_color(quality: int) -> Color:
	match quality:
		EquipmentQuality.COMMON: return Color.WHITE
		EquipmentQuality.RARE: return Color(0.2, 0.6, 1.0)  # 蓝色
		EquipmentQuality.EPIC: return Color(1.0, 0.3, 0.3)   # 红色
		_: return Color.WHITE

# 获取品质加成系数
static func get_quality_multiplier(quality: int) -> float:
	match quality:
		EquipmentQuality.COMMON: return 1.0
		EquipmentQuality.RARE: return 1.5
		EquipmentQuality.EPIC: return 2.0
		_: return 1.0

# 工厂方法：创建随机装备
static func create_random_equipment(level: int = 1) -> EquipmentData:
	var eq = EquipmentData.new()
	var quality_roll = randf()
	
	# 品质概率
	if quality_roll < 0.6:
		eq.quality = EquipmentQuality.COMMON
	elif quality_roll < 0.9:
		eq.quality = EquipmentQuality.RARE
	else:
		eq.quality = EquipmentQuality.EPIC
	
	var multiplier = get_quality_multiplier(eq.quality)
	
	# 类型
	var type_roll = randf()
	if type_roll < 0.4:
		eq.equipment_type = EquipmentType.WEAPON
		eq.equipment_name = _get_weapon_name(eq.quality)
		eq.stat_bonus = int((5 + level * 3) * multiplier)
		eq.description = "增加攻击力的武器"
	elif type_roll < 0.7:
		eq.equipment_type = EquipmentType.ARMOR
		eq.equipment_name = _get_armor_name(eq.quality)
		eq.stat_bonus = int((3 + level * 2) * multiplier)
		eq.description = "增加防御力的护甲"
	else:
		eq.equipment_type = EquipmentType.SPECIAL
		eq.equipment_name = _get_special_name(eq.quality)
		eq.stat_bonus = int((2 + level * 1) * multiplier)
		eq.crit_bonus = 0.05 * multiplier
		eq.description = "增加暴击率的特殊装备"
	
	eq.price = int((10 + level * 5) * multiplier)
	return eq

static func _get_weapon_name(quality: int) -> String:
	var names_common = ["木剑", "石斧", "骨刀"]
	var names_rare = ["铁剑", "钢刀", "银斧"]
	var names_epic = ["龙剑", "神刀", "天斧"]
	
	match quality:
		EquipmentQuality.COMMON: return names_common[randi() % 3]
		EquipmentQuality.RARE: return names_rare[randi() % 3]
		EquipmentQuality.EPIC: return names_epic[randi() % 3]
		_: return "武器"

static func _get_armor_name(quality: int) -> String:
	var names_common = ["布衣", "皮甲", "木盾"]
	var names_rare = ["铁甲", "钢盾", "锁甲"]
	var names_epic = ["龙甲", "神盾", "天衣"]
	
	match quality:
		EquipmentQuality.COMMON: return names_common[randi() % 3]
		EquipmentQuality.RARE: return names_rare[randi() % 3]
		EquipmentQuality.EPIC: return names_epic[randi() % 3]
		_: return "护甲"

static func _get_special_name(quality: int) -> String:
	var names_common = ["幸运符", "力量戒", "敏捷靴"]
	var names_rare = ["精金戒指", "加速护符", "暴击徽章"]
	var names_epic = ["神器戒指", "神圣护符", "传说徽章"]
	
	match quality:
		EquipmentQuality.COMMON: return names_common[randi() % 3]
		EquipmentQuality.RARE: return names_rare[randi() % 3]
		EquipmentQuality.EPIC: return names_epic[randi() % 3]
		_: return "特殊装备"
