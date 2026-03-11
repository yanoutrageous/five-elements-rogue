extends Node2D

# 获取我们左侧阵地的 5 个纸人视觉占位符
@onready var compass_visuals = [
	$CompassVisual/ColorRect,
	$CompassVisual/ColorRect2,
	$CompassVisual/ColorRect3,
	$CompassVisual/ColorRect4,
	$CompassVisual/ColorRect5
]

# 核心：我们预设好 5 个绝对固定的屏幕物理坐标
var target_positions = [
	Vector2(300, 300), # Index 0: 【死门】 (最靠右/靠前，凸出迎击敌方)
	Vector2(150, 100), # Index 1: 【生门】 (上方)
	Vector2(50,  200), # Index 2: 【生门】 (左上后排)
	Vector2(50,  400), # Index 3: 【生门】 (左下后排)
	Vector2(150, 500)  # Index 4: 【生门】 (下方)
]

func _ready():
	print(">>> 灰盒测试：战场初始化完成 <<<")
	
	# 初始化：统一修改方块大小，并瞬间摆放到预设阵型上
	for i in range(compass_visuals.size()):
		compass_visuals[i].size = Vector2(80, 80) # 把白色小点放大成 80x80 的方块
	
	update_visuals_instant()
	
	# 将下方按钮的点击事件，连接到我们写的函数上
	$Button.pressed.connect(_on_button_pressed)

# 点击按钮时触发的核心逻辑
func _on_button_pressed():
	print("-> 玩家按下按钮，顺时针拨动罗盘！")
	
	# 1. 底层数据轮转：把队尾移到队头
	var last_item = compass_visuals.pop_back()
	compass_visuals.push_front(last_item)
	
	# 2. 表现层：播放平滑位移动画
	animate_rotation()

# 瞬间刷新视觉（用于初始化）
func update_visuals_instant():
	for i in range(compass_visuals.size()):
		compass_visuals[i].position = target_positions[i]
		# 极其直观的视觉反馈：谁在 0 号死门位，谁就变成刺眼的红色！
		compass_visuals[i].color = Color.ORANGE_RED if i == 0 else Color.LIGHT_GRAY

# 核心表现：使用 Tween 协程动画库，让方块平滑移动
func animate_rotation():
	var tween = create_tween().set_parallel(true) # set_parallel 让所有方块同时起步移动
	for i in range(compass_visuals.size()):
		var node = compass_visuals[i]
		# 用 0.3 秒的时间，平滑移动到新的目标位置
		tween.tween_property(node, "position", target_positions[i], 0.3).set_trans(Tween.TRANS_SINE)
		# 颜色也跟着平滑渐变（转到死门的变红，退回生门的变灰）
		tween.tween_property(node, "color", Color.ORANGE_RED if i == 0 else Color.LIGHT_GRAY, 0.3)
