extends BehaviorData
class_name passive_lock_on
func modify_reachable_targets(target_pool: Array[HeroSlot], _source_slot: HeroSlot, _executor: Behavior) -> Array[HeroSlot]:
	var marked_targets = target_pool.filter(func(slot: HeroSlot) -> bool:
		# Check if any active passive Behavior has the name "Marked"
		return slot.hero.active_passives.any(func(b: Behavior) -> bool:
			return b.data.name == "Marked"
		)
	)
	# If we didn't find any marked targets, just use the normal candidates
	if marked_targets.is_empty():
		return target_pool
		
	return marked_targets
