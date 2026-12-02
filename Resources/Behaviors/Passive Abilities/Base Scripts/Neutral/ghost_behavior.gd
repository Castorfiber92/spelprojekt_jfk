extends BehaviorData
class_name passive_ghost
# This behavior simply removes a stealthed unit from available targets, ignoring taunts etc.
# When the target INITIATES ITS ACTION or takes damage, the stealth effect is lost
func modify_initial_targets(target_pool: Array[HeroSlot], defender_slot: HeroSlot, _executor: Behavior) -> Array[HeroSlot]:
	# Remove this stealthed unit from the valid primary target pool
	if _executor.current_stacks > 0:
		return target_pool.filter(func(slot: HeroSlot) -> bool:
			return slot != defender_slot
		)
	return target_pool

func on_damage_taken(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	_executor.current_stacks = 0
	
func on_execute_action(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	_executor.current_stacks = 0
