extends Node

# --- 核心枚举与数据结构 ---
enum Element { NONE, GOLD, WOOD, WATER, FIRE, EARTH }

# 【底层铁律】：隐性生克乘区，必须使用常量字典查表，禁止 If-Else 判断
const ELEMENT_SYNERGY_DICT = {
	# 格式: { "底色_引爆色" : 乘区系数 }
	"WOOD_FIRE": 1.5,   # 木底+火收尾 -> 相生 (大吉)
	"WATER_FIRE": 0.6,  # 水底+火收尾 -> 相克 (大凶)
	# ... 其他五行组合可后续填表
}

# 模拟：伤害载荷 (由技能或普攻生成)
class DamagePayload:
	var element: Element
	var base_atk: float
	var multiplier: float
	var is_single_target: bool
	var crit_chance: float # 0.0 到 1.0
	var is_simulation: bool # ★ 干跑预演隔离墙标记 ★
	var has_true_dmg_tag: bool
	
	func _init(_ele, _atk, _mult, _single, _crit, _sim = false, _true_dmg = false):
		element = _ele
		base_atk = _atk
		multiplier = _mult
		is_single_target = _single
		crit_chance = _crit
		is_simulation = _sim
		has_true_dmg_tag = _true_dmg

# 模拟：实体状态 (纸人或怪物)
class EntityData:
	var name: String
	var hp: float = 100.0
	var def: float = 20.0
	var in_death_gate: bool # 是否处于【死门】
	# 炉鼎印记变量 (独立挂载，防被常规 Buff 净化)
	var vessel_elem: Element = Element.NONE
	var vessel_stacks: int = 0
	
	func _init(_name, _in_death):
		name = _name
		in_death_gate = _in_death

func _ready():
	print("\n========== 奇门罗盘：数学管线与炉鼎结算器 ==========\n")
	
	var boss = EntityData.new("Boss-五行尸尊", true) # Boss 站在死门测试
	
	# 测试 1：常规死门单体受击 (验证 2.0 倍阵位放大)
	print(">>> 场景 1：【金系】单体斩击，Boss 位于死门 <<<")
	var payload_1 = DamagePayload.new(Element.GOLD, 25.0, 1.0, true, 0.0)
	process_attack(payload_1, boss)
	
	# 测试 2：同气炼鼎 (验证同色防呆，只叠层数无额外收益)
	print("\n>>> 场景 2：【木系】种煞，连续两次同色攻击 <<<")
	var payload_2 = DamagePayload.new(Element.WOOD, 18.0, 1.0, true, 0.0)
	process_attack(payload_2, boss) # 第1层
	process_attack(payload_2, boss) # 第2层
	
	# 测试 3：异气冲煞 (验证相生查表 1.5 倍核爆)
	print("\n>>> 场景 3：【火系】引爆，触发木生火相生核爆 <<<")
	var payload_3 = DamagePayload.new(Element.FIRE, 30.0, 1.5, false, 0.0) # AOE
	process_attack(payload_3, boss)
	
	# 测试 4：干跑预演隔离墙 (验证 is_simulation 拦截暴击 RNG)
	print("\n>>> 场景 4：玩家 UI 准星悬停【预演】，含有 50% 暴击率 <<<")
	var payload_sim = DamagePayload.new(Element.GOLD, 25.0, 1.0, true, 0.5, true) # is_simulation = true
	process_attack(payload_sim, boss)

# --- 核心管线：攻击结算 ---
func process_attack(payload: DamagePayload, target: EntityData):
	print("--- 结算开始: 目标 [%s] 当前血量 %.1f ---" % [target.name, target.hp])
	
	var reaction_multiplier = 1.0
	
	# 1. 炉鼎机制判定
	if payload.element != Element.NONE:
		if target.vessel_elem == Element.NONE:
			target.vessel_elem = payload.element
			target.vessel_stacks = 1
			print(" -> [同气炼鼎] 首次挂载印记：%s (1层)" % element_to_str(payload.element))
		elif target.vessel_elem == payload.element:
			if target.vessel_stacks < 3:
				target.vessel_stacks += 1
				print(" -> [同色防呆] 印记叠加：%s (%d层)，无额外收益。" % [element_to_str(payload.element), target.vessel_stacks])
			else:
				print(" -> [警告: 走火入魔] 满层同色强打！触发毁灭性真伤反噬！")
		else:
			# 异气冲煞！查表提取生克系数
			var reaction_key = element_to_str(target.vessel_elem) + "_" + element_to_str(payload.element)
			if ELEMENT_SYNERGY_DICT.has(reaction_key):
				reaction_multiplier = ELEMENT_SYNERGY_DICT[reaction_key]
				var omen = "【大吉(相生)】" if reaction_multiplier > 1.0 else "【大凶(相克)】"
				print(" -> [异气冲煞] 触发反应！组合: %s，提取乘区系数 %.1f %s" % [reaction_key, reaction_multiplier, omen])
			else:
				print(" -> [异气冲煞] 触发基础爆破！印记清空。")
			# 清空炉鼎
			target.vessel_elem = Element.NONE
			target.vessel_stacks = 0

	# 2. 干跑预演拦截 RNG
	var is_crit = false
	if payload.is_simulation:
		# 【防爆墙】：只要是预演，绝对不调用随机数，强制不暴击
		is_crit = false 
	else:
		# 真实演算才走 RNG
		is_crit = randf() < payload.crit_chance

	# 3. 绝对标准化流水线公式
	var p_base = payload.base_atk * payload.multiplier
	var p_multi = max(0.1, 1.0) # 暂无额外增减伤 Buff
	var effective_def = 0.0 if payload.has_true_dmg_tag else target.def
	var p_def_ratio = 100.0 / (100.0 + effective_def)
	
	# 【死门】单体伤害 2.0 倍
	var p_pos = 2.0 if (target.in_death_gate and payload.is_single_target) else 1.0 
	
	var p_crit = 1.5 if is_crit else 1.0
	
	# 最终聚合
	var final_damage = max(1, p_base * p_multi * p_def_ratio * p_pos * reaction_multiplier * p_crit)
	
	if payload.is_simulation:
		print(" -> [UI预演结果] 预计造成伤害: %.1f (★ 彻底拦截随机暴击)" % final_damage)
	else:
		target.hp -= final_damage
		print(" -> [真实伤害结算] 基础(%.1f) x 防御比(%.2f) x 阵位(%.1f) x 生克(%.1f) x 暴击(%.1f) = %.1f" 
			% [p_base, p_def_ratio, p_pos, reaction_multiplier, p_crit, final_damage])
		print(" -> 结算后目标剩余血量: %.1f" % target.hp)
	print("--------------------------------------------------")

func element_to_str(el: Element) -> String:
	match el:
		Element.GOLD: return "GOLD"
		Element.WOOD: return "WOOD"
		Element.WATER: return "WATER"
		Element.FIRE: return "FIRE"
		Element.EARTH: return "EARTH"
	return "NONE"
