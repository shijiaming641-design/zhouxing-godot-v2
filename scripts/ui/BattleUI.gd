## 战斗UI
## BattleUI - 战斗界面管理

extends Control
class_name BattleUI

## 信号
signal action_selected(action: int)
signal cheat_activated()

## UI元素
@onready var player_hp_label: Label = $Panel/PlayerHP
@onready var enemy_hp_label: Label = $Panel/EnemyHP
@onready var player_hp_bar: ProgressBar = $Panel/PlayerHPBar
@onready var enemy_hp_bar: ProgressBar = $Panel/EnemyHPBar
@onready var action_buttons: HBoxContainer = $ActionButtons
@onready var rock_button: Button = $ActionButtons/RockButton
@onready var scissors_button: Button = $ActionButtons/ScissorsButton
@onready var paper_button: Button = $ActionButtons/PaperButton
@onready var combo_label: Label = $ComboLabel
@onready var result_label: Label = $ResultLabel
@onready var cheat_button: Button = $CheatButton

## 游戏数据
var battle_manager: BattleManager = null
var player_data: PlayerData = null
var enemy_data: EnemyData = null
var cheat_mode: bool = false

func _ready() -> void:
	# 连接按钮信号
	rock_button.pressed.connect(_on_rock_pressed)
	scissors_button.pressed.connect(_on_scissors_pressed)
	paper_button.pressed.connect(_on_paper_pressed)
	cheat_button.pressed.connect(_on_cheat_pressed)
	
	# 初始隐藏
	result_label.visible = false

## 初始化UI
func setup(battle_mgr: BattleManager, player: PlayerData, enemy: EnemyData) -> void:
	battle_manager = battle_mgr
	player_data = player
	enemy_data = enemy
	
	# 连接战斗信号
	battle_manager.round_resolved.connect(_on_round_resolved)
	battle_manager.battle_ended.connect(_on_battle_ended)
	battle_manager.player_action_selected.connect(_on_player_action)
	battle_manager.ai_action_selected.connect(_on_ai_action)
	
	# 更新UI
	_update_hp_display()
	_update_buttons()

## 更新HP显示
func _update_hp_display() -> void:
	if player_data and enemy_data:
		var player_percent = float(player_data.current_health) / float(player_data.max_health)
		var enemy_percent = float(enemy_data.current_health) / float(enemy_data.max_health)
		
		player_hp_bar.value = player_percent * 100
		enemy_hp_bar.value = enemy_percent * 100
		
		player_hp_label.text = "%d / %d" % [player_data.current_health, player_data.max_health]
		enemy_hp_label.text = "%d / %d" % [enemy_data.current_health, enemy_data.max_health]

## 更新按钮状态
func _update_buttons() -> void:
	rock_button.disabled = false
	scissors_button.disabled = false
	paper_button.disabled = false

## 按钮回调
func _on_rock_pressed() -> void:
	action_selected.emit(0)  # 石头

func _on_scissors_pressed() -> void:
	action_selected.emit(1)  # 剪刀

func _on_paper_pressed() -> void:
	action_selected.emit(2)  # 布

func _on_cheat_pressed() -> void:
	cheat_activated.emit()

## 回合结果回调
func _on_round_resolved(result: int, player_damage: int, enemy_damage: int) -> void:
	result_label.visible = true
	
	match result:
		1:
			result_label.text = "你赢了! 造成 %d 伤害" % enemy_damage
			result_label.modulate = Color.GREEN
		-1:
			result_label.text = "你输了! 受到 %d 伤害" % player_damage
			result_label.modulate = Color.RED
		0:
			result_label.text = "平局! 充能+1"
			result_label.modulate = Color.YELLOW
	
	_update_hp_display()

## 战斗结束回调
func _on_battle_ended(victory: bool, rewards: Dictionary) -> void:
	rock_button.disabled = true
	scissors_button.disabled = true
	paper_button.disabled = true
	
	result_label.visible = true
	if victory:
		result_label.text = "战斗胜利!"
		result_label.modulate = Color.GREEN
	else:
		result_label.text = "战斗失败..."
		result_label.modulate = Color.RED

## 玩家出招回调
func _on_player_action(action: int) -> void:
	var action_names = ["石头✊", "剪刀✌️", "布✋"]
	combo_label.text = "你: %s" % action_names[action]

## AI出招回调
func _on_ai_action(action: int) -> void:
	var action_names = ["石头✊", "剪刀✌️", "布✋"]
	combo_label.text += " vs AI: %s" % action_names[action]
