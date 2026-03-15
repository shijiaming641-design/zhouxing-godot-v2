## 地图节点类型
## NodeType - 地图上每个节点的类型

extends Node
class_name MapNode

## 节点类型枚举
enum NodeType {
	BATTLE,    ## 战斗节点 (红色)
	EVENT,     ## 事件节点 (蓝色)
	SHOP,      ## 商店节点 (浅蓝色)
	REST,      ## 休息节点 (绿色)
	TREASURE,  ## 宝箱节点 (金色)
	LOTTERY,   ## 抽奖节点 (紫色)
	BOSS       ## BOSS节点 (深紫色)
}

## 节点属性
var node_id: String = ""           ## 唯一标识
var node_type: NodeType = NodeType.BATTLE  ## 节点类型
var layer: int = 0                 ## 所在层级 (0-3)
var position: Vector2 = Vector2.ZERO      ## 在地图上的位置
var is_completed: bool = false    ## 是否已完成
var is_accessible: bool = false   ## 是否可访问（当前层级）
var connected_nodes: Array[MapNode] = []   ## 连接的下一层节点

func _init(type: NodeType = NodeType.BATTLE, layer_idx: int = 0):
	self.node_type = type
	self.layer = layer_idx
	self.node_id = "%s_%d_%d" % [NodeType.keys()[type], layer_idx, randi() % 10000]

## 获取节点显示颜色
func get_node_color() -> Color:
	match node_type:
		NodeType.BATTLE:  return Color(0.9, 0.2, 0.2)   # 红色
		NodeType.EVENT:   return Color(0.2, 0.5, 0.9)   # 蓝色
		NodeType.SHOP:    return Color(0.4, 0.7, 0.9)   # 浅蓝色
		NodeType.REST:    return Color(0.2, 0.8, 0.3)   # 绿色
		NodeType.TREASURE: return Color(0.9, 0.8, 0.2) # 金色
		NodeType.LOTTERY: return Color(0.7, 0.3, 0.8)  # 紫色
		NodeType.BOSS:    return Color(0.4, 0.1, 0.5)  # 深紫色
	return Color.WHITE

## 获取节点类型名称
func get_type_name() -> String:
	return NodeType.keys()[node_type]

## 连接下一个节点
func connect_to(node: MapNode):
	if node not in connected_nodes:
		connected_nodes.append(node)

## 检查是否可以前往
func can_visit() -> bool:
	return is_accessible and not is_completed

## 标记为已完成
func mark_completed():
	is_completed = true

## 标记为可访问
func set_accessible(accessible: bool):
	is_accessible = accessible
