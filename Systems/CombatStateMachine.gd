extends Node

# 严格按照 GDD 定义的 6 大微观时序 
enum Phase {
	PHASE_0_DOT,
	PHASE_1_RESOURCE,
	PHASE_2_AI_TARGETING,
	PHASE_3_PLAYER_ACTION,
	PHASE_4_END_TURN_SETTLEMENT,
	PHASE_5_ENEMY_ACTION,
	PHASE_6_ROUND_END
}

var current_phase: Phase = Phase.PHASE_0_DOT
var current_round: int = 1

# 模拟局内行动资源 [cite: 11]
var ap_points: int = 3 # 香火 (全队共享的核心行动点) [cite: 13]
var ap_fragments: int = 0 # 香灰 (2钱合成1炷香火) 

func _ready():
	print("\n========== 奇门罗盘：微观状态机时序验证 ==========\n")
	print(">>> 战斗开始！进入第 %d 回合 <<<" % current_round)
	execute_phase()

# 核心齿轮：驱动阶段运转
func execute_phase():
	match current_phase:
		Phase.PHASE_0_DOT:
			print("[Phase 0] DOT结算：结算尸毒等持续伤害... (若怪被毒死，立即清空其红线) [cite: 33]")
			advance_phase(Phase.PHASE_1_RESOURCE)
			
		Phase.PHASE_1_RESOURCE:
			print("[Phase 1] 资源配发：结算生门存活者的【香灰】产出... [cite: 34]")
			# 模拟：处于生门的存活纸人，每有 1 人必定产出 1 钱【香灰】 [cite: 15]
			var alive_in_shengmen = 4 
			ap_fragments += alive_in_shengmen
			print(" -> 产出 %d 钱香灰。当前香灰总计: %d" % [alive_in_shengmen, ap_fragments])
			
			# 2 钱【香灰】 = 自动合成 1 炷【香火】 
			if ap_fragments >= 2:
				var gained_ap = ap_fragments / 2
				ap_points += gained_ap
				ap_fragments = ap_fragments % 2
				print(" -> 自动合成 %d 炷香火！当前可用香火: %d" % [gained_ap, ap_points])
			advance_phase(Phase.PHASE_2_AI_TARGETING)
			
		Phase.PHASE_2_AI_TARGETING:
			print("[Phase 2] AI索敌：生成全体怪物的明牌意图红线... [cite: 35]")
			advance_phase(Phase.PHASE_3_PLAYER_ACTION)
			
		Phase.PHASE_3_PLAYER_ACTION:
			print("[Phase 3] 玩家操作：UI 解锁。等待玩家转盘预演或施放技能... [cite: 36]")
			# 模拟玩家出牌消耗资源
			print(" -> (模拟玩家行动结束，交出 1 次普攻和 1 次转盘，消耗 2 炷香火)")
			ap_points -= 2
			advance_phase(Phase.PHASE_4_END_TURN_SETTLEMENT)
			
		Phase.PHASE_4_END_TURN_SETTLEMENT:
			print("[Phase 4] 期末结算：结算未行动者，统一挂载【守备】状态... [cite: 37]")
			print(" -> 为本回合未消耗过香火的主动技能施放者，获得临时 15% 最终伤害减免 [cite: 17]")
			advance_phase(Phase.PHASE_5_ENEMY_ACTION)
			
		Phase.PHASE_5_ENEMY_ACTION:
			print("[Phase 5] 敌方行动：按红线执行。若为 AOE，强制无视红线攻击全场... [cite: 38]")
			advance_phase(Phase.PHASE_6_ROUND_END)
			
		Phase.PHASE_6_ROUND_END:
			print("[Phase 6] 回合结束：Buff 时效 -1，判定【阴气入体】，触发底层自动存档... [cite: 39]")
			
			# 阴气入体 (Soft Enrage) [cite: 18]
			if current_round >= 10:
				print(" -> [警告] 普通战第 10 回合触发软狂暴！强制扣除全队 15% 最大真实 HP，敌方攻击永久 +20%！ [cite: 18]")
			else:
				print(" -> 回合结束，系统自动序列化存档。")
				
			print("\n--------------------------------------------------\n")
			
			# 模拟推进到下一回合 (测试运行 2 个回合即停止)
			if current_round < 2:
				current_round += 1
				current_phase = Phase.PHASE_0_DOT
				print(">>> 进入第 %d 回合 <<<" % current_round)
				# 延迟调用下一回合，模拟真实的引擎帧循环流转
				call_deferred("execute_phase") 
			else:
				print("========== 状态机时序验证完成 ==========")

# 状态切换器
func advance_phase(next_phase: Phase):
	current_phase = next_phase
	# 使用 call_deferred 可以避免在同一帧内发生极深的函数调用嵌套（防爆栈）
	call_deferred("execute_phase")
