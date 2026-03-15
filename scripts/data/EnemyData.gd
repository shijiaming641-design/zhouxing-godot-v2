extends Resource
class_name EnemyData

# 敌人数据资源
@export var enemy_name: String = "敌人"
@export var enemy_type: int = EnemyAIType.FIXED  # EnemyAIType枚举

# 属性
@export var max_health: int = 50
@export var current_health: int = 50
@export var attack: int = 8
@export var defense: int = 3
@export var crit_rate: float = 0.05

# AI特定属性
@export var fixed_gesture: int = Gesture.ROCK  # 11型固定出招
@export var dual_gestures: Array[int] = [Gesture.ROCK, Gesture.PAPER]  # 10型双招循环
@export var dynamic_weight: float = 0.5  # 00型倾向权重

# BOSS阶段（01型）
@export var boss_phase: int = 1
@export var phase2_health_ratio: float = 0.6  # 第二阶段血量比例
@export var phase3_health_ratio: float = 0.3  # 第三阶段血量比例

# AI状态
var _dual_index: int = 0

func _init() -> void:
	current_health = max_health

# 获取当前应该出的手势
func get_ai_gesture(player_history: Array[int] = [], player_gesture: Gesture = Gesture.ROCK) -> Gesture:
	match enemy_type:
		EnemyAIType.FIXED:
			return _get_fixed_gesture()
		EnemyAIType.DUAL_LOOP:
			return _get_dual_gesture()
		EnemyAIType.DYNAMIC:
			return _get_dynamic_gesture(player_history, player_gesture)
		EnemyAIType.BOSS:
			return _get_boss_gesture()
	return Gesture.ROCK

# 11型：固定出招
func _get_fixed_gesture() -> Gesture:
	return fixed_gesture

# 10型：双招循环
func _get_dual_gesture() -> Gesture:
	var gesture = dual_gestures[_dual_index]
	_dual_index = (_dual_index + 1) % dual_gestures.size()
	return gesture

# 00型：动态策略 - 分析玩家倾向
func _get_dynamic_gesture(player_history: Array[int], player_gesture: Gesture) -> Gesture:
	if player_history.size() < 3:
		# 数据不足，随机出
		return _random_gesture()
	
	# 分析玩家最近3次出拳倾向
	var rock_count := 0
	var scissors_count := 0
	var paper_count := 0
	
	for g in player_history:
		match g:
			Gesture.ROCK: rock_count += 1
			Gesture.SCISSORS: scissors_count += 1
			Gesture.PAPER: paper_count += 1
	
	# 玩家最常出石头 -> 出布克制
	if rock_count >= 2:
		return Gesture.PAPER
	# 玩家最常出剪刀 -> 出石头克制
	elif scissors_count >= 2:
		return Gesture.ROCK
	# 玩家最常出布 -> 出剪刀克制
	elif paper_count >= 2:
		return Gesture.SCISSORS
	
	# 随机应变
	return _random_gesture()

# 01型：BOSS三阶段
func _get_boss_gesture(player's_gesture: Gesture = Gesture.ROCK) -> Gesture:
	var health_ratio = float(current_health) / float(max_health)
	
	if health_ratio > phase2_health_ratio:
		# 第一阶段：固定石头
		return Gesture.ROCK
	elif health_ratio > phase3_health_ratio:
		# 第二阶段：固定剪刀
		return Gesture.SCISSORS
	else:
		# 第三阶段：克制玩家当前手势
		return _counter_gesture(player's_gesture)

# 克制关系
func _counter_gesture(g: Gesture) -> Gesture:
	match g:
		Gesture.ROCK: return Gesture.PAPER
		Gesture.SCISSORS: return Gesture.ROCK
		Gesture.PAPER: return Gesture.SCISSORS
		_: return Gesture.ROCK

# 随机手势
func _random_gesture() -> Gesture:
	return randi() % 3

# 检查是否进入下一阶段
func check_phase_transition() -> bool:
	if enemy_type != EnemyAIType.BOSS:
		return false
	
	var health_ratio = float(current_health) / float(max_health)
	var new_phase = 1
	
	if health_ratio <= phase3_health_ratio:
		new_phase = 3
	elif health_ratio <= phase2_health_ratio:
		new_phase = 2
	
	if new_phase != boss_phase:
		boss_phase = new_phase
		return true
	return false
