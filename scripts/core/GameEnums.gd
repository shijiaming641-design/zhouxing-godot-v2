# 战斗手势枚举
enum Gesture {
	ROCK = 0,    # 石头 ✊
	SCISSORS = 1, # 剪刀 ✌️
	PAPER = 2    # 布 ✋
}

# 手势胜负关系：winner[attacker][defender] = true 表示attacker赢
const GESTURE_WIN := {
	Gesture.ROCK: {
		Gesture.ROCK: false,
		Gesture.SCISSORS: true,
		Gesture.PAPER: false
	},
	Gesture.SCISSORS: {
		Gesture.ROCK: false,
		Gesture.SCISSORS: false,
		Gesture.PAPER: true
	},
	Gesture.PAPER: {
		Gesture.ROCK: true,
		Gesture.SCISSORS: false,
		Gesture.PAPER: false
	}
}

# 职业枚举
enum JobClass {
	EXPLORER,   # 探索者
	IMMORTAL,   # 长生者
	ADVENTURER, # 冒险家
	SWORDSMAN,  # 剑士
	TANK        # 坦克
}

# 装备品质枚举
enum EquipmentQuality {
	COMMON = 0,   # 白色
	RARE = 1,     # 蓝色
	EPIC = 2      # 红色
}

# 装备类型枚举
enum EquipmentType {
	WEAPON,     # 攻击类
	ARMOR,      # 防御类
	SPECIAL     # 特殊类
}

# 敌人AI类型枚举
enum EnemyAIType {
	FIXED = 11,      # 11型：固定出招
	DUAL_LOOP = 10,  # 10型：双招循环
	DYNAMIC = 00,    # 00型：动态策略
	BOSS = 01        # 01型：BOSS三阶段
}

# 战斗结果枚举
enum BattleResult {
	WIN,
	LOSE,
	DRAW
}

# 获取手势名称
static func get_gesture_name(gesture: Gesture) -> String:
	match gesture:
		Gesture.ROCK: return "石头"
		Gesture.SCISSORS: return "剪刀"
		Gesture.PAPER: return "布"
		_: return "未知"

# 获取职业名称
static func get_job_name(job: JobClass) -> String:
	match job:
		JobClass.EXPLORER: return "探索者"
		JobClass.IMMORTAL: return "长生者"
		JobClass.ADVENTURER: return "冒险家"
		JobClass.SWORDSMAN: return "剑士"
		JobClass.TANK: return "坦克"
		_: return "未知"

# 获取品质名称
static func get_quality_name(quality: EquipmentQuality) -> String:
	match quality:
		EquipmentQuality.COMMON: return "白色"
		EquipmentQuality.RARE: return "蓝色"
		EquipmentQuality.EPIC: return "红色"
		_: return "未知"
