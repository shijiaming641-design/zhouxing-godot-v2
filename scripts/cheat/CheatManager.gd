## 外挂管理器
## CheatManager - 外挂模式管理

extends Node
class_name CheatManager

## 单例
static var instance: CheatManager

## 外挂状态
var cheat_enabled: bool = false
var charge_points: int = 0  # 充能点数
var peek_available: bool = false  # 是否可以偷看

## 配置
const CHARGE_PER_DRAW: int = 1  # 平局获得充能点数
const PEEK_COST: int = 1  # 偷看消耗

func _ready() -> void:
	instance = self

## 玩家平局时调用
func on_draw() -> void:
	if cheat_enabled:
		charge_points += CHARGE_PER_DRAW
		peek_available = true
		print("充能点数+1，当前: %d" % charge_points)

## 激活偷看
func activate_peek() -> bool:
	if cheat_enabled and charge_points >= PEEK_COST and peek_available:
		charge_points -= PEEK_COST
		peek_available = false
		return true
	return false

## 开启/关闭外挂
func set_cheat_enabled(enabled: bool) -> void:
	cheat_enabled = enabled
	if not enabled:
		charge_points = 0
		peek_available = false
	print("外挂模式: %s" % ("开启" if enabled else "关闭"))

## 获取AI出招提示（偷看功能）
func get_ai_hint(enemy_ai: EnemyAI, enemy_data: EnemyData, player_history: Array[int]) -> String:
	var action = enemy_ai.decide(enemy_data, -1, 0, player_history)
	var action_names = ["石头✊", "剪刀✌️", "布✋"]
	return action_names[action]

## 获取当前状态
func get_status() -> Dictionary:
	return {
		"enabled": cheat_enabled,
		"charge_points": charge_points,
		"peek_available": peek_available
	}
