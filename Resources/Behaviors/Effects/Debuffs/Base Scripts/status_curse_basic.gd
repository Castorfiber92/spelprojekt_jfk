extends BehaviorData
class_name status_curse

func on_round_end(_combatContext: CombatContext, _executor: Behavior, attack_history: Variant = null) -> void:
	var effect = _executor.create_effect(BuffEffect, _combatContext.source, _combatContext.source)
	effect.origin = CombatEffect.EffectOrigin.STATUS_TICK
	GameEvents.effect_created.emit(effect)

func on_death(_combatContext: CombatContext, _executor: Behavior, _attack_history: Variant = null) -> void:
	for target in _combatContext.targets:
		var effect = _executor.create_effect(DamageEffect, target, _combatContext.source)
		effect.value = _executor.current_stacks
		GameEvents.effect_created.emit(effect)
