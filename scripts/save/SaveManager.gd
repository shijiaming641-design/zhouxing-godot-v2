## 存档管理器
## SaveManager - 本地存档管理

extends Node
class_name SaveManager

## 存档目录
const SAVE_DIR = "user://saves/"
const SAVE_FILE = "save_%d.json"

## 最大存档数
const MAX_SAVES = 3

## 存档数据结构
class SaveSlot:
	var slot_id: int
	var save_time: int
	var player_name: String
	var current_floor: int
	var player_level: int
	var play_time: int  # 秒

func _ready() -> void:
	# 确保存档目录存在
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

## 保存游戏
func save_game(slot_id: int, game_manager: GameManager) -> bool:
	var save_path = SAVE_DIR + SAVE_FILE % slot_id
	
	var save_data = {
		"version": "1.0",
		"save_time": Time.get_unix_time_from_system(),
		"player": game_manager.player_data.to_dict() if game_manager.player_data else {},
		"current_floor": game_manager.current_floor,
		"charge_points": game_manager.charge_points
	}
	
	var json_string = JSON.stringify(save_data)
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	
	if file:
		file.store_string(json_string)
		file.close()
		print("存档成功: 槽位%d" % slot_id)
		return true
	else:
		print("存档失败!")
		return false

## 加载游戏
func load_game(slot_id: int) -> Dictionary:
	var save_path = SAVE_DIR + SAVE_FILE % slot_id
	
	if not FileAccess.file_exists(save_path):
		print("存档不存在: 槽位%d" % slot_id)
		return {}
	
	var file = FileAccess.open(save_path, FileAccess.READ)
	
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			return json.data
		else:
			print("存档解析失败!")
			return {}
	
	return {}

## 获取存档列表
func get_save_list() -> Array[SaveSlot]:
	var saves: Array[SaveSlot] = []
	
	for i in range(MAX_SAVES):
		var slot = SaveSlot.new()
		slot.slot_id = i
		
		var save_data = load_game(i)
		if save_data.size() > 0:
			slot.save_time = save_data.get("save_time", 0)
			slot.player_name = save_data.get("player", {}).get("player_name", "未知")
			slot.current_floor = save_data.get("current_floor", 0)
			slot.player_level = save_data.get("player", {}).get("level", 1)
		else:
			slot.save_time = 0
			slot.player_name = "(空)"
			slot.current_floor = 0
			slot.player_level = 1
		
		saves.append(slot)
	
	return saves

## 删除存档
func delete_save(slot_id: int) -> bool:
	var save_path = SAVE_DIR + SAVE_FILE % slot_id
	
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
		print("删除存档: 槽位%d" % slot_id)
		return true
	
	return false

## 快速保存（自动存档）
func quick_save(game_manager: GameManager) -> bool:
	return save_game(0, game_manager)

## 快速加载
func quick_load() -> Dictionary:
	return load_game(0)
