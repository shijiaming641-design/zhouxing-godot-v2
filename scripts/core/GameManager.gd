## 游戏管理器
## GameManager - 全局游戏状态管理

extends Node
class_name GameManager

## 单例模式
static var instance: GameManager

## 游戏状态
enum GameState {
	MENU,
	MAP,
	BATTLE,
	EVENT,
	SHOP,
	GAME_OVER,
	VICTORY
}

var current_state: GameState = GameState.MENU
var current_floor: int = 0  # 当前层数 (0-3)

## 游戏数据
var player_data: PlayerData = null
var current_enemy: EnemyData = null

## 战斗管理
var battle_manager: BattleManager = null

## 地图管理
var map_generator: MapGenerator = null
var current_node: MapNode = null

## 存档管理
var save_manager: SaveManager = null

## 经济系统
var charge_points: int = 0  # 充能点数（外挂模式用）

## 外挂模式
var cheat_mode: bool = false

func _ready() -> void:
	# 单例
	instance = self
	
	# 初始化子系统
	_init_systems()
	
	# 切换到菜单状态
	change_state(GameState.MENU)

func _init_systems() -> void:
	# 创建战斗管理器
	battle_manager = BattleManager.new()
	add_child(battle_manager)
	battle_manager.battle_ended.connect(_on_battle_ended)
	
	# 创建地图生成器
	map_generator = MapGenerator.new()
	add_child(map_generator)
	
	# 创建存档管理器
	save_manager = SaveManager.new()
	add_child(save_manager)

## 切换游戏状态
func change_state(new_state: GameState) -> void:
	# 退出当前状态
	_exit_state(current_state)
	
	current_state = new_state
	
	# 进入新状态
	_enter_state(new_state)

func _enter_state(state: GameState) -> void:
	match state:
		GameState.MENU:
			print("进入主菜单")
		GameState.MAP:
			print("进入地图, 第%d层" % current_floor)
			# 生成地图
			if map_generator.all_layers.size() == 0:
				map_generator.generate_map()
		GameState.BATTLE:
			print("进入战斗")
		GameState.EVENT:
			print("进入事件")
		GameState.SHOP:
			print("进入商店")
		GameState.GAME_OVER:
			print("游戏结束")
		GameState.VICTORY:
			print("通关胜利")

func _exit_state(state: GameState) -> void:
	match state:
		GameState.BATTLE:
			# 清理战斗
			pass
		_:
			pass

## 开始新游戏
func new_game() -> void:
	# 创建新玩家
	player_data = PlayerData.new()
	player_data.player_name = "探险者"
	player_data.job_class = 0
	player_data.max_health = 100
	player_data.current_health = 100
	player_data.attack = 10
	player_data.defense = 5
	player_data.crit_rate = 0.1
	player_data.gold = 50
	player_data.charge_points = 0
	
	current_floor = 0
	charge_points = 0
	cheat_mode = false
	
	# 生成地图
	map_generator.generate_map()
	
	# 切换到地图
	change_state(GameState.MAP)

## 加载存档
func load_game(save_data: Dictionary) -> void:
	# 从存档数据恢复
	player_data = PlayerData.new()
	player_data.from_dict(save_data.get("player", {}))
	current_floor = save_data.get("current_floor", 0)
	
	# 切换到地图
	change_state(GameState.MAP)

## 进入战斗
func start_battle(enemy: EnemyData) -> void:
	current_enemy = enemy
	change_state(GameState.BATTLE)
	battle_manager.start_battle(player_data, enemy)

## 战斗结束回调
func _on_battle_ended(victory: bool, rewards: Dictionary) -> void:
	if victory:
		# 发放奖励
		if rewards.has("gold"):
			player_data.gold += rewards["gold"]
		if rewards.has("experience"):
			# 升级逻辑
			pass
		if rewards.has("equipment"):
			player_data.add_equipment(rewards["equipment"])
		
		# 进入下一层
		_move_to_next_node()
	else:
		change_state(GameState.GAME_OVER)

## 移动到下一节点
func _move_to_next_node() -> void:
	# TODO: 实现节点选择逻辑
	current_floor += 1
	if current_floor >= 4:
		change_state(GameState.VICTORY)
	else:
		change_state(GameState.MAP)

## 进入事件节点
func trigger_event(event_type: String) -> void:
	change_state(GameState.EVENT)
	# TODO: 实现事件逻辑

## 进入商店
func open_shop() -> void:
	change_state(GameState.SHOP)

## 使用充能点数（外挂模式）
func use_charge_point() -> bool:
	if charge_points > 0:
		charge_points -= 1
		return true
	return false

## 开启作弊模式
func enable_cheat_mode() -> void:
	cheat_mode = true
	print("外挂模式已开启")

## 获取玩家数据
func get_player() -> PlayerData:
	return player_data
