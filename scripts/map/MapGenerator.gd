## 地图生成器
## MapGenerator - 生成4层地图结构

extends Node
class_name MapGenerator

## 地图配置
const MAP_LAYERS: int = 4              ## 总层数
const NODES_PER_LAYER_MIN: int = 3      ## 每层最少节点数
const NODES_PER_LAYER_MAX: int = 5      ## 每层最多节点数

## 节点类型权重 (每层)
var layer_weights: Array = [
	{MapNode.NodeType.BATTLE: 40, MapNode.NodeType.EVENT: 30, MapNode.NodeType.SHOP: 15, MapNode.NodeType.REST: 15},
	{MapNode.NodeType.BATTLE: 35, MapNode.NodeType.EVENT: 25, MapNode.NodeType.SHOP: 20, MapNode.NodeType.REST: 10, MapNode.NodeType.TREASURE: 10},
	{MapNode.NodeType.BATTLE: 40, MapNode.NodeType.EVENT: 20, MapNode.NodeType.LOTTERY: 15, MapNode.NodeType.TREASURE: 15, MapNode.NodeType.SHOP: 10},
	{MapNode.NodeType.BOSS: 100}  ## 第四层只能是BOSS
]

## 生成的地图数据
var all_layers: Array = []  ## Array[Array[MapNode]]
var all_nodes: Dictionary = {}  ## node_id -> MapNode

func _ready():
	generate_map()

## 生成完整地图
func generate_map():
	all_layers.clear()
	all_nodes.clear()
	
	# 逐层生成节点
	for layer_idx in range(MAP_LAYERS):
		var layer_nodes = _generate_layer(layer_idx)
		all_layers.append(layer_nodes)
		
		# 添加到节点字典
		for node in layer_nodes:
			all_nodes[node.node_id] = node
	
	# 生成层间连接
	_connect_layers()
	
	# 设置起始节点为可访问
	_set_start_accessible()
	
	print("地图生成完成: %d 层, %d 节点" % [MAP_LAYERS, all_nodes.size()])

## 生成单层节点
func _generate_layer(layer_idx: int) -> Array[MapNode]:
	var nodes: Array[MapNode] = []
	var node_count = randi_range(NODES_PER_LAYER_MIN, NODES_PER_LAYER_MAX)
	
	# 第四层特殊处理 - 只能是BOSS
	if layer_idx == MAP_LAYERS - 1:
		var boss_node = MapNode.new(MapNode.NodeType.BOSS, layer_idx)
		boss_node.position = Vector2(400, 50 + layer_idx * 150)
		nodes.append(boss_node)
		return nodes
	
	# 计算节点类型权重
	var weights = layer_weights[layer_idx]
	var types = weights.keys()
	var weights_values = weights.values()
	
	# 生成节点
	var start_x = 100.0
	var spacing_x = 150.0
	
	for i in range(node_count):
		# 根据权重随机选择类型
		var selected_type = _weighted_random(types, weights_values)
		var node = MapNode.new(selected_type, layer_idx)
		
		# 设置位置 (从左到右分布)
		node.position = Vector2(start_x + i * spacing_x, 50 + layer_idx * 150)
		
		nodes.append(node)
	
	return nodes

## 加权随机选择
func _weighted_random(keys: Array, weights: Array) -> Variant:
	var total_weight = 0
	for w in weights:
		total_weight += w
	
	var random_value = randi() % total_weight
	var current_weight = 0
	
	for i in range(keys.size()):
		current_weight += weights[i]
		if random_value < current_weight:
			return keys[i]
	
	return keys[0]

## 连接各层之间的节点
func _connect_layers():
	for layer_idx in range(MAP_LAYERS - 1):
		var current_layer = all_layers[layer_idx]
		var next_layer = all_layers[layer_idx + 1]
		
		for current_node in current_layer:
			# 每个节点连接到下一层的1-2个随机节点
			var connection_count = randi_range(1, min(2, next_layer.size()))
			var shuffled_next = next_layer.duplicate()
			shuffled_next.shuffle()
			
			for i in range(connection_count):
				if i < shuffled_next.size():
					current_node.connect_to(shuffled_next[i])

## 设置起始节点可访问
func _set_start_accessible():
	if all_layers.size() > 0 and all_layers[0].size() > 0:
		for node in all_layers[0]:
			node.set_accessible(true)

## 获取指定层的节点
func get_layer_nodes(layer_idx: int) -> Array[MapNode]:
	if layer_idx >= 0 and layer_idx < all_layers.size():
		return all_layers[layer_idx]
	return []

## 获取当前可访问的节点
func get_accessible_nodes() -> Array[MapNode]:
	var accessible: Array[MapNode] = []
	for layer in all_layers:
		for node in layer:
			if node.can_visit():
				accessible.append(node)
	return accessible

## 获取节点ID对应的节点
func get_node_by_id(node_id: String) -> MapNode:
	return all_nodes.get(node_id)

## 重置地图（重新生成）
func reset_map():
	generate_map()
