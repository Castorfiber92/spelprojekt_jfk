extends PurchaseableData
class_name BehaviorData

@export_category("Type Settings")
enum BehaviorType { PASSIVE, ACTIVE, BUFF, STAT }
@export var type: BehaviorType = BehaviorType.PASSIVE
@export_category("Basic Settings")
@export var value = 0
@export var min_value = 0
@export var max_value = 0
@export_range(0,100) var modification_priority: int = 0
@export_category("Targeting Settings")
@export var targeting: Dictionary[Enums.TriggerEvent, TargetingProfile] = {}
func get_targeting(trigger: Enums.TriggerEvent = Enums.TriggerEvent.DEFAULT) -> TargetingProfile:
	if targeting.has(trigger):
		return targeting[trigger]
	return targeting.get(Enums.TriggerEvent.DEFAULT, null)
@export_category("Crit Settings")
# A probability decimal between 0.0 and 1.0 (e.g., 0.15 for 15%). Leave at 1.0 for guaranteed effects.
@export var proc_chance: float = 1.0
# If this ability procs a critical hit, what should the value be multiplied by? (e.g. 2.0 for double)
@export_range(0,3) var crit_multiplier: float = 2
# Forcefully flips effect.is_crit to true if this behavior procs successfully
@export var force_critical_strike: bool = false
@export var trigger_on_innate_crit: bool = false
#Default is set at action animation, set to null inside the behaviors if no animation should trigger
@export_category("Animation Settings")
@export var animation : String = "action"
@export var animation_duration : float = 0.15
@export_category("Buff Settings")
@export var base_stacks: int = 0 # 0 if not applicable
@export var add_stacks : bool = true # false if the applied buff shouldn't increase existing stacks of same effect
@export var status_type : Enums.StatusType = Enums.StatusType.NEUTRAL
@export var blocks_action : bool = false
@export var behaviors_to_apply: Array[BehaviorData] = []

# ==============================================================================
# VIRTUAL COMBAT HOOKS (Override in child BehaviorData scripts for autocomplete)
# ==============================================================================

# --- Trigger Event Lifecycle Hooks ---

func on_execute_action(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_start_of_battle(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_turn_start(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_turn_end(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_attack(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_damage_dealt(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_damage_taken(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_death(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_any_death(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

func on_round_end(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	pass

# --- Effect Modification Hooks ---

func modify_outgoing_effect(_effect: CombatEffect, _executor: Behavior) -> void:
	pass

func _execute_outgoing_modification(_effect: CombatEffect) -> void:
	pass

func modify_incoming_effect(_effect: CombatEffect, _executor: Behavior) -> void:
	pass

func _execute_incoming_modification(_effect: CombatEffect, _executor: Behavior) -> void:
	pass
	
func _execute_stat_modification(_stat_wrapper: Dictionary) -> void:
	pass

# --- Payload & Target Modification Hooks ---

func _execute_behavior_payload_override(_combatContext: CombatContext, _executor: Behavior, _trigger_data: Variant) -> void:
	pass

func modify_initial_targets(target_pool: Array[HeroSlot], _source_slot: HeroSlot, _executor: Behavior) -> Array[HeroSlot]:
	return target_pool

func modify_defender_final_targets(target_pool: Array[HeroSlot], _defender_slot: HeroSlot, _executor: Behavior) -> Array[HeroSlot]:
	return target_pool

func modify_reachable_targets(target_pool: Array[HeroSlot], _source_slot: HeroSlot, _executor: Behavior) -> Array[HeroSlot]:
	return target_pool

func modify_attacker_final_targets(resolved: Array[HeroSlot], _reachable: Array[HeroSlot], _executor: Behavior) -> Array[HeroSlot]:
	return resolved
