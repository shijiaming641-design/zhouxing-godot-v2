## 事件管理器
## EventManager - 处理随机事件

extends Node
class_name EventManager

## 事件类型
enum EventType {
	GOLD_REWARD,       # 获得金币
	HEAL,              # 恢复生命
	DAMAGE,            # 损失生命
	EQUIPMENT_REWARD,  # 获得装备
	MYSTERY,           # 神秘事件
	REST               # 休息（恢复）
}

## 事件数据
class GameEvent:
	var event_id: String
	var event_type: EventType
	var title: String
	var description: String
	var options: Array[String] = []
	var effects: Dictionary = {}

## 所有事件
var all_events: Array[GameEvent] = []

func _ready() -> void:
	_init_events()

## 初始化事件库
func _init_events() -> void:
	# 金币事件
	var gold_event = GameEvent.new()
	gold_event.event_id = "gold_001"
	gold_event.event_type = EventType.GOLD_REWARD
	gold_event.title = "意外的宝藏"
	gold_event.description = "你在角落发现了一些金币！"
	gold_event.options = ["收下"]
	gold_event.effects = {"gold": randi_range(10, 30)}
	all_events.append(gold_event)
	
	# 恢复事件
	var heal_event = GameEvent.new()
	heal_event.event_id = "heal_001"
	heal_event.event_type = EventType.HEAL
	heal_event.title = "神奇泉水"
	heal_event.description = "你发现了一口神奇的泉水，可以恢复生命。"
	heal_event.options = ["饮用"]
	heal_event.effects = {"heal": randi_range(20, 40)}
	all_events.append(heal_event)
	
	# 伤害事件
	var damage_event = GameEvent.new()
	damage_event.event_id = "damage_001"
	damage_event.event_type = EventType.DAMAGE
	damage_event.title = "陷阱!"
	damage_event.description = "你不小心触发了陷阱!"
	damage_event.options = ["承受伤害"]
	damage_event.effects = {"damage": randi_range(10, 20)}
	all_events.append(damage_event)
	
	# 休息事件
	var rest_event = GameEvent.new()
	rest_event.event_id = "rest_001"
	rest_event.event_type = EventType.REST
	rest_event.title = "安全的营地"
	rest_event.description = "你找到了一个安全的营地，可以好好休息一下。"
	rest_event.options = ["休息"]
	rest_event.effects = {"heal": 50, "full_heal": true}
	all_events.append(rest_event)
	
	# 神秘事件
	var mystery_event = GameEvent.new()
	mystery_event.event_id = "mystery_001"
	mystery_event.event_type = EventType.MYSTERY
	mystery_event.title = "神秘的商人"
	mystery_event.description = "一个神秘的商人出现在你面前。"
	mystery_event.options = ["查看商品", "离开"]
	mystery_event.effects = {"shop": true}
	all_events.append(mystery_event)

## 随机触发一个事件
func trigger_random_event() -> GameEvent:
	if all_events.size() == 0:
		return null
	
	var index = randi() % all_events.size()
	return all_events[index]

## 根据类型触发事件
func trigger_event_by_type(event_type: EventType) -> GameEvent:
	for event in all_events:
		if event.event_type == event_type:
			return event
	return null

## 处理事件选择
func handle_event_choice(event: GameEvent, choice_index: int) -> Dictionary:
	var result = {"success": false, "message": ""}
	
	if choice_index >= event.options.size():
		return result
	
	match event.event_type:
		EventType.GOLD_REWARD:
			result = {"success": true, "gold": event.effects.get("gold", 0)}
		EventType.HEAL:
			result = {"success": true, "heal": event.effects.get("heal", 0)}
		EventType.DAMAGE:
			result = {"success": true, "damage": event.effects.get("damage", 0)}
		EventType.REST:
			result = {"success": true, "heal": event.effects.get("heal", 0), "full_heal": event.effects.get("full_heal", false)}
		EventType.MYSTERY:
			if choice_index == 0:
				result = {"success": true, "open_shop": true}
			else:
				result = {"success": true, "skip": true}
	
	return result
