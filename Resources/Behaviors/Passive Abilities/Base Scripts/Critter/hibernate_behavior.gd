extends BehaviorData
class_name passive_hibernate

func modify_incoming_effect(_effect: CombatEffect, _executor: Behavior) -> void:
	if not _effect is DamageEffect:
		return
	if _effect.value >= _executor.owner_hero.current_hp and _executor.current_stacks > 0:
		_effect.value = 0
		_executor.current_stacks = 0
		var heal_effect = _executor.create_effect(HealEffect, _effect.target, _effect.target, true)
		heal_effect.value = _executor.owner_hero.get_base_stat(Enums.StatType.HP)
		GameEvents.effect_created.emit(heal_effect)
