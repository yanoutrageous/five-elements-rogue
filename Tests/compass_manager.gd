extends Node

# 核心物理阵列，绝对固定的 Array[5]
var compass_array: Array = [null, null, null, null, null]

# 模拟实体类（白盒测试专用，后续会被正式的 Entity 类替代）
class DummyEntity:
	var entity_name: String
	var is_tombstone: bool = false
	
	func _init(_name: String, _is_tombstone: bool = false):
		entity_name = _name
		is_tombstone = _is_tombstone

func _ready():
	print("========== 奇门罗盘：底层阵列验证测试 ==========\n")
	
	# 1. 初始化测试数据
	compass_array[0] = DummyEntity.new("土系-夯土陶俑 (坦克)")
	compass_array[1] = DummyEntity.new("水系-溺水鬼 (辅助)")
	compass_array[2] = DummyEntity.new("金系-斩罗刹 (输出)")
	compass_array[3] = DummyEntity.new("火系-提灯煞 (输出)")
	compass_array[4] = DummyEntity.new("木系-蛊花童 (种煞)")
	
	print("--- 初始罗盘状态 ---")
	print_compass_state()
	
	# 2. 验证顺时针旋转罗盘 (假设玩家向右拨动)
	print("\n--- 玩家操作：顺时针旋转罗盘 1 格 ---")
	rotate_compass(1)
	print_compass_state()
	
	# 3. 验证阵亡塌缩防雷机制 (模拟死门位的角色被打死)
	print("\n--- 战斗事件：死门位角色受到致命伤 ---")
	handle_death(0) 
	print_compass_state()
	
	# 4. 验证带着墓碑继续旋转
	print("\n--- 玩家操作：带着墓碑继续逆时针旋转 1 格 ---")
	rotate_compass(-1)
	print_compass_state()

# 核心机能：拨动罗盘 (direction: 1 为顺时针, -1 为逆时针)
func rotate_compass(direction: int):
	if direction == 1:
		# 顺时针：把队尾移到队头
		var last_item = compass_array.pop_back()
		compass_array.push_front(last_item)
	elif direction == -1:
		# 逆时针：把队头移到队尾
		var first_item = compass_array.pop_front()
		compass_array.push_back(first_item)

# 核心机能：边界防雷与阵亡塌缩
func handle_death(index: int):
	var dead_entity = compass_array[index]
	print("[系统触发] 实体阵亡: ", dead_entity.entity_name, " -> 原位生成免疫锁定的空槽/墓碑！")
	# 【底层铁律】：绝对禁止 remove()，原地替换为全属性为 0 的墓碑
	compass_array[index] = DummyEntity.new("【空槽/墓碑】", true)

# 打印工具：输出当前控制台状态
func print_compass_state():
	for i in range(compass_array.size()):
		var entity = compass_array[i]
		# Index 0 永远是高危死门
		var pos_name = "【死门(高危)】" if i == 0 else "【生门(隐蔽)】"
		print("物理 Index ", i, " ", pos_name, " : ", entity.entity_name)
