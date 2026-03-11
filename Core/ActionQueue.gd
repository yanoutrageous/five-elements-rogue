extends Node

# 模拟：单次攻击表现指令载荷
class CombatAction:
	var actor_name: String
	var target_name: String
	var damage: int
	var is_dead: bool
	var reaction_reward: String # 记录反应收益 (回血、产香灰等)

	func _init(_actor, _target, _dmg, _dead = false, _reward = ""):
		actor_name = _actor
		target_name = _target
		damage = _dmg
		is_dead = _dead
		reaction_reward = _reward

# 核心队列
var action_queue: Array[CombatAction] = []
var is_processing: bool = false

func _ready():
	print("\n========== 奇门罗盘：协程动画队列与表现层解耦 ==========\n")
	
	print("[系统] 玩家点击施放技能，底层逻辑在 1 毫秒内瞬间算完，并将表现压入队列...\n")
	
	# 指令 1：普通的一击
	action_queue.append(CombatAction.new("木系-蛊花童", "野猪妖", 15))
	
	# 指令 2：模拟【鞭尸合法化】
	# 怪物其实在上一步已经被判定死亡（血量为负），但由于水生木的群攻核爆，需要先派发全队回血收益，再将其销毁
	action_queue.append(CombatAction.new("水系-洛水神女", "残血的游魂", 999, true, "【水生木】全队满额回血！"))

	# 开始播放放映机
	process_queue()

# 核心放映机：利用 await 严格控制表现层时序
func process_queue():
	if is_processing: return
	is_processing = true
	
	while action_queue.size() > 0:
		var current_action = action_queue.pop_front()
		await play_action(current_action)
		
	print("\n========== 所有指令表现播放完毕，UI 重新解锁 ==========")
	is_processing = false

# 播放单条指令：严格遵循 GDD 的协程播放顺序
func play_action(action: CombatAction):
	print(">>> 开始执行指令: [%s] 攻击 [%s] <<<" % [action.actor_name, action.target_name])
	
	# 步骤 1：await 攻击动作
	print("  [表现] 播放攻击动作特效... (await 0.5 秒)")
	await get_tree().create_timer(0.5).timeout 
	
	# 步骤 2：执行底层真实扣血/派发引爆收益
	print("  [逻辑] 底层真实扣血: %d" % action.damage)
	if action.reaction_reward != "":
		print("  [逻辑] 触发【鞭尸合法化】！残血溢出不影响反应，派发收益：%s" % action.reaction_reward)
		
	# 步骤 3：await 受击飘字
	print("  [表现] 弹出鲜红的受击飘字... (await 0.5 秒)")
	await get_tree().create_timer(0.5).timeout
	
	# 步骤 4：await 死亡销毁
	if action.is_dead:
		print("  [表现] 目标血量清零，播放纸人化为飞灰动画... (await 1.0 秒)")
		await get_tree().create_timer(1.0).timeout
		print("  [逻辑] 安全销毁模型，原位生成墓碑空槽！")
	else:
		print("  [表现] 目标受击后退，恢复待机姿态。")
	
	print("--------------------------------------------------")
