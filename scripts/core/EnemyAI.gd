## 敌人AI
## EnemyAI - 根据敌人类型决定出招策略

extends Node
class_name EnemyAI

## 敌人类型
enum EnemyType {
	FIXED_11 = 11,      # 固定型：永远出同一种
	DUAL_10 = 10,       # 双招循环：两种招式交替
	DYNAMIC_00 = 00,     # 动态策略：分析玩家倾向
	BOSS_01 = 01        # BOSS：三阶段机制
}

## 猜拳动作
enum RPSAction {
	ROCK = 0,     # 石头
	SCISSORS = 1, # 剪刀
	PAPER = 2     # 布
}

## 决定AI出招
## 返回: 0=石头, 1=剪刀, 2=布
func decide(enemy_data: EnemyData, player_last_action: int, turn: int, player_history: Array[int]) -> int:
	var enemy_type = enemy_data.enemy_type
	
	match enemy_type:
		EnemyType.FIXED_11:
			return _fixed_ai(enemy_data)
		EnemyType.DUAL_10:
			return _dual_ai(enemy_data, turn)
		EnemyType.DYNAMIC_00:
			return _dynamic_ai(enemy_data, player_history)
		EnemyType.BOSS_01:
			return _boss_ai(enemy_data, player_last_action, turn, player_history)
	
	return randi() % 3

## 11型：永远出固定招式
func _fixed_ai(enemy_data: EnemyData) -> int:
	return enemy_data.fixed_move

## 10型：双招循环
func _dual_ai(enemy_data: EnemyData, turn: int) -> int:
	if enemy_data.dual_sequence.size() >= 2:
		return enemy_data.dual_sequence[turn % 2]
	return randi() % 3

## 00型：动态策略 - 分析玩家倾向
func _dynamic_ai(enemy_data: EnemyData, player_history: Array[int]) -> int:
	if player_history.size() == 0:
		return randi() % 3
	
	# 分析玩家最近3次的出招倾向
	var recent_moves = _get_recent_moves(player_history, 3)
	var tendency = _analyze_tendency(recent_moves)
	
	# 难度系数：0.5 = 50%几率反制玩家
	var difficulty = enemy_data.ai_difficulty
	
	if randf() < difficulty and tendency != -1:
		# 反制玩家的倾向
		return (tendency + 1) % 3
	
	return randi() % 3

## BOSS：01型 - 三阶段机制
func _boss_ai(enemy_data: EnemyData, player_last_action: int, turn: int, player_history: Array[int]) -> int:
	match enemy_data.boss_phase:
		0:  # 第一阶段：固定循环 石头->布->剪刀->石头
			return _boss_phase1(turn)
		1:  # 第二阶段：信物检查
			return _boss_phase2(enemy_data, player_last_action)
		2:  # 第三阶段：终极读心
			return _boss_phase3(player_last_action)
	
	return randi() % 3

## BOSS第一阶段：固定循环
func _boss_phase1(turn: int) -> int:
	# 石头(0) -> 布(2) -> 剪刀(1) -> 循环
	var sequence = [0, 2, 1]
	return sequence[turn % 3]

## BOSS第二阶段：信物检查
func _boss_phase2(enemy_data: EnemyData, player_last_action: int) -> int:
	# 50%几率反制玩家
	if randf() < 0.5 and player_last_action >= 0:
		return (player_last_action + 1) % 3
	
	# 50%随机
	return randi() % 3

## BOSS第三阶段：终极读心
func _boss_phase3(player_last_action: int) -> int:
	# 80%几率读心反制
	if randf() < 0.8 and player_last_action >= 0:
		return (player_last_action + 1) % 3
	
	# 20%随机
	return randi() % 3

## 获取最近N次出招
func _get_recent_moves(history: Array[int], count: int) -> Array[int]:
	var result: Array[int] = []
	var start_idx = max(0, history.size() - count)
	for i in range(start_idx, history.size()):
		result.append(history[i])
	return result

## 分析玩家倾向
## 返回: 0/1/2 表示最常出的招，或者-1表示无法判断
func _analyze_tendency(moves: Array[int]) -> int:
	if moves.size() == 0:
		return -1
	
	var counts = {0: 0, 1: 0, 2: 0}
	for move in moves:
		if move in counts:
			counts[move] += 1
	
	var max_count = 0
	var tendency = -1
	for move in counts:
		if counts[move] > max_count:
			max_count = counts[move]
			tendency = move
	
	return tendency
