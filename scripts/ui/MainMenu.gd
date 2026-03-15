## 主菜单
## MainMenu - 游戏主菜单

extends Control
class_name MainMenu

## 信号
signal new_game_pressed()
signal continue_pressed()
signal settings_pressed()
signal quit_pressed()

## UI元素
@onready var new_game_button: Button = $VBoxContainer/NewGameButton
@onready var continue_button: Button = $VBoxContainer/ContinueButton
@onready var settings_button: Button = $VBoxContainer/SettingsButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var title_label: Label = $TitleLabel
@onready var version_label: Label = $VersionLabel

func _ready() -> void:
	# 连接按钮信号
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# 检查是否有存档
	_check_save_exists()
	
	# 设置版本号
	version_label.text = "v1.0.0"

func _check_save_exists() -> void:
	var save_manager = SaveManager.new()
	var saves = save_manager.get_save_list()
	
	# 检查0号槽位是否有存档
	continue_button.disabled = true
	for save in saves:
		if save.save_time > 0:
			continue_button.disabled = false
			break

func _on_new_game_pressed() -> void:
	new_game_pressed.emit()

func _on_continue_pressed() -> void:
	continue_pressed.emit()

func _on_settings_pressed() -> void:
	settings_pressed.emit()

func _on_quit_pressed() -> void:
	quit_pressed.emit()

## 开始新游戏
func start_new_game() -> void:
	var game_manager = GameManager.new()
	add_child(game_manager)
	game_manager.new_game()
	
	# 切换到游戏场景
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

## 继续游戏
func continue_game() -> void:
	var save_manager = SaveManager.new()
	var save_data = save_manager.quick_load()
	
	if save_data.size() > 0:
		var game_manager = GameManager.new()
		add_child(game_manager)
		game_manager.load_game(save_data)
		
		get_tree().change_scene_to_file("res://scenes/Game.tscn")

## 退出游戏
func quit_game() -> void:
	get_tree().quit()
