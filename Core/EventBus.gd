extends Node

# ========== 奇门罗盘：全局事件总线 ==========
# 任何跨系统的通知，都在这里集中注册。严禁跨节点直接调用方法修改数据！

# --- 回合与时序信号 ---
signal phase_changed(new_phase_name: String) # 状态机切换阶段时发出
signal round_started(round_num: int)         # 新回合开始时发出

# --- 罗盘与阵位信号 ---
signal compass_rotated(direction: int)       # 罗盘发生旋转时发出 (1顺时针, -1逆时针)
signal entity_died(array_index: int)         # 实体死亡塌缩为墓碑时发出

# --- 战斗与结算信号 ---
signal action_enqueued()                     # 有新指令压入表现队列时发出
signal action_queue_finished()               # 队列清空，UI重新解锁时发出
signal damage_dealt(target: String, dmg: int, reaction: String) # 造成伤害时发出

# --- 资源信号 ---
signal resource_updated(ap: int, fragments: int) # 香火或香灰变动时发出，通知 UI 更新
