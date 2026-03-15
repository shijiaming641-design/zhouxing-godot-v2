## 战斗管理器
## BattleManager - 处理同步猜拳战斗的核心逻辑

extends Node
class_name BattleManager

## 信号
signal battle_started(enemy_name: String)
signal round_started(round_num: int)
signal player_action_selected(action: int)
signal ai_action_selected(action: int)
signal round_resolved(result: int, player_damage: int, enemy_damage: int)
signal battle_ended(victory: bool, rewards: Dictionary)

## 战斗状态
enum BattleState {
	NOT_STARTED,
	READY,
	PLAYER_TURN,
	AI_TURN,
	RESOLVING,
	VICTORY,
	DEFEAT
}

var current_state: BattleState = BattleState.NOT_STARTED
var current_round: int = 0

## 战斗数据
var player_data: PlayerData = null
var enemy_data: EnemyData = null
var enemy_ai: EnemyAI = null

## 玩家历史出招记录（用于AI分析）
var player_history: Array[int] = []

## 连招相关
var current_combo: Array[int] = []
const COMBO_LENGTH: int = 3

func _ready() -> void:
	enemy_ai = EnemyAI.new()
	add_child(enemy_ai)

## 开始战斗
func start_battle(player: PlayerData, enemy: EnemyData) -> void:
	player_data = player
	enemy_data = enemy
	current_round = 0
	player_history.clear()
	current_combo.clear()
	
	enemy_data.current_health = enemy_data.max_health
	
	current_state = BattleState.READY
	battle_started.emit(enemy_data.enemy_name)
	
	_start_round()

## 开始新回合
func _start_round() -> void:
	current_round += 1
	current_state = BattleState.PLAYER_TURN
	round_started.emit(current_round)

## 玩家选择出招
## action: 0=石头, 1=剪刀, 2=布
func player_action(action: int) -> void:
	if current_state != BattleState.PLAYER_TURN:
		return
	
	if action < 0 or action > 2:
		return
	
	# 记录出招
	player_history.append(action)
	current_combo.append(action)
	if current_combo.size() > COMBO_LENGTH:
		current_combo.pop_front()
	
	player_action_selected.emit(action)
	
	# 进入AI决策阶段
	current_state = BattleState.AI_TURN
	_resolve_round(action)

## AI决策
func _resolve_round(player_action: int) -> void:
	# AI选择
	var ai_action = enemy_ai.decide(enemy_data, player_action, current_round, player_history)
	ai_action_selected.emit(ai_action)
	
	# 结算结果
	var result = _calculate_result(player_action, ai_action)
	var player_damage = 0
	var enemy_damage = 0
	
	match result:
		1:  # 玩家赢
			enemy_damage = _calculate_damage(player_data.get_total_attack(), enemy_data.defense, player_data.get_total_crit_rate())
			enemy_data.current_health -= enemy_damage
		-1: # 玩家输
			player_damage = _calculate_damage(enemy_data.attack, player_data.get_total_defense(), 0.0)
			player_data.current_health -= player_damage
		0:  # 平局
			# 平局时玩家获得1点充能
			player_data.charge_points += 1
	
	# 检查连招
	var combo_bonus = _check_combo()
	if combo_bonus > 0:
		enemy_data.current_health -= combo_bonus
		enemy_damage += combo_bonus
	
	current_state = BattleState.RESOLVING
	round_resolved.emit(result, player_damage, enemy_damage)
	
	# 检查战斗结束
	_check_battle_end()

## 计算猜拳结果
## 返回: 1=玩家赢, 0=平, -1=玩家输
func _calculate_result(player_action: int, ai_action: int) -> int:
	if player_action == ai_action:
		return 0  # 平局
	
	# 石头(0) > 剪刀(1) > 布(2) > 石头(0)
	var win_conditions = {
		0: 1,  # 石头赢剪刀
		1: 2,  # 剪刀赢布
		2: 0   # 布赢石头
	}
	
	if win_conditions[player_action] == ai_action:
		return 1  # 玩家赢
	else:
		return -1 # 玩家输

## 计算伤害
func _calculate_damage(attack: int, defense: int, crit_rate: float) -> int:
	var damage = attack - defense
	if damage < 1:
		damage = 1
	
	# 暴击判定
	if randf() < crit_rate:
		damage *= 2
	
	return damage

## 检查连招
func _check_combo() -> int:
	# 连招：石头->剪刀->布 = 额外20伤害
	if current_combo.size() >= 3:
		if current_combo[0] == 0 and current_combo[1] == 1 and current_combo[2] == 2:
			current_combo.clear()
			return 20
	
	# 其他连招组合可以在这里添加
	return 0

## 检查战斗结束
func _check_battle_end() -> void:
	if enemy_data.current_health <= 0:
		_end_battle(true)
	elif player_data.current_health <= 0:
		_end_battle(false)
	else:
		# 继续下一回合
		await get_tree().create_timer(1.0).timeout
		_start_round()

## 结束战斗
func _end_battle(victory: bool) -> void:
	current_state = BattleState.VICTORY if victory else BattleState.DEFEAT
	
	var rewards = {}
	if victory:
		rewards = {
			"gold": randi_range(10, 25),
			"experience": randi_range(1, 9)
		}
		# 随机掉落装备
		if randf() < 0.3:
			rewards["equipment"] = _generate_random_equipment()
	
	battle_ended.emit(victory, rewards)

## 生成随机装备
func _generate_random_equipment() -> EquipmentData:
	var eq = EquipmentData.new()
	eq.item_name = "随机装备"
	eq.equipment_type = randi() % 3
	eq.quality = randi() % 3
	eq.stat_bonus = randi_range(1, 5)
	return eq

## 获取当前状态
func get_state() -> BattleState:
	return current_state
