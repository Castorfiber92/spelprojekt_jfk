class_name TargetingSolver

## Primary Entry Point: Resolves team allocations, lane ranges, and target formats
static func resolve_targets(
	behavior: Behavior, 
	source_slot: HeroSlot, 
	manager: CombatManager, 
	trigger: Enums.TriggerEvent = Enums.TriggerEvent.DEFAULT
) -> Array[HeroSlot]:
	var profile: TargetingProfile = behavior.data.get_targeting(trigger)
	if not profile:
		return [] as Array[HeroSlot]

	var candidates: Array[HeroSlot] = []
	var caster_faction = behavior.owner_hero.faction
	var faction_name: String = Enums.Faction.keys()[caster_faction]
	var target_name: String = Enums.Team.keys()[profile.target_team]
	print("[%s] %s (%s) -> targeting %s" % [faction_name, behavior.owner_hero.hero_data.name, behavior.data.name, target_name])
	
	match profile.target_team:
		Enums.Team.SELF: 
			return [source_slot]
		Enums.Team.FRIEND: 
			candidates = manager.get_friendly_slots(caster_faction)
			if not profile.allow_self:
				candidates = candidates.filter(func(slot): return slot != source_slot)
		Enums.Team.ENEMY: 
			candidates = manager.get_enemy_slots(caster_faction)
	
	if candidates.is_empty():
		return [] as Array[HeroSlot]
	
	var all_living_slots = candidates.filter(func(slot): return slot and slot.hero != null)
	
	# 1. Evaluate range rules and row protections
	var reachables = filter_by_range(candidates, source_slot, behavior, profile)
	
	# 2. Run Defender Modifiers if targeting an enemy team
	if profile.target_team == Enums.Team.ENEMY:
		reachables = apply_defender_hooks(reachables)
		
	# 3. Attacker filters valid targets AFTER range & taunt rules
	if source_slot and source_slot.hero:
		for b in source_slot.hero.active_passives:
			reachables = b.modify_targets("modify_reachable_targets", reachables, source_slot)
		
	# 4. Apply structural target type profiles
	return apply_target_type(reachables, all_living_slots, source_slot, profile)


static func filter_by_range(candidates: Array[HeroSlot], source_slot: HeroSlot, behavior: Behavior, profile: TargetingProfile) -> Array[HeroSlot]:
	var active_candidates = candidates.filter(func(slot): return slot and slot.hero != null)
	
	if source_slot.hero:
		for b in source_slot.hero.active_passives:
			active_candidates = b.modify_targets("modify_initial_targets", active_candidates, source_slot)
	
	if profile.target_team == Enums.Team.ENEMY:
		var pool_snapshot = active_candidates.duplicate()
		for slot in pool_snapshot:
			if slot and slot.hero:
				for b in slot.hero.active_passives:
					active_candidates = b.modify_targets("modify_initial_targets", active_candidates, slot)
	
	# 0 falls back to the hero's base range stat; 1, 2, or 3 explicitly overrides it
	var action_range: int = profile.range if profile.range > 0 else behavior.owner_hero.get_base_stat(Enums.StatType.RANGE)
	
	# Range 0 fallback if hero also has 0 range -> Self only
	if action_range == 0:
		return [source_slot] if active_candidates.has(source_slot) else ([] as Array[HeroSlot])
	
	# Range 3 -> Any valid slot regardless of row
	if action_range >= 3:
		return active_candidates
		
	var frontline = active_candidates.filter(func(slot): return slot.index <= 1)
	var backline = active_candidates.filter(func(slot): return slot.index > 1)
	
	# Range 2 -> Backline priority (falls back to frontline if backline is empty)
	if action_range == 2:
		return backline if not backline.is_empty() else frontline
	
	# Range 1 -> Frontline + exposed backline
	var is_front_alive = func(idx: int) -> bool:
		return active_candidates.any(func(slot): return slot.index == idx)
		
	var exposed_backline = backline.filter(func(slot):
		match slot.index:
			2: return not is_front_alive.call(0)
			3: return not is_front_alive.call(0) and not is_front_alive.call(1)
			4: return not is_front_alive.call(1)
		return false
	)
	
	return frontline + exposed_backline


## Defender Hook Interceptor: Allows target slots to attract focus (Taunts)
static func apply_defender_hooks(reachables: Array[HeroSlot]) -> Array[HeroSlot]:
	var updated_pool = reachables.duplicate()
	for slot in reachables:
		if slot and slot.hero:
			for b in slot.hero.active_passives:
				updated_pool = b.modify_targets("modify_defender_final_targets", updated_pool, slot)
	return updated_pool


## Layout Engine
static func apply_target_type(pool: Array[HeroSlot], all_living_slots: Array[HeroSlot], source_slot: HeroSlot, profile: TargetingProfile) -> Array[HeroSlot]:
	if pool.is_empty(): 
		return [] as Array[HeroSlot]
		
	var resolved: Array[HeroSlot] = []
	
	match profile.target_type:
		Enums.Target.ALL:
			resolved = pool.duplicate()
			
		Enums.Target.SINGLE:
			var candidates = pool.duplicate()
			candidates.shuffle()
			var count = clampi(profile.target_count, 1, candidates.size())
			resolved = candidates.slice(0, count)
			
		Enums.Target.MULTI:
			for i in range(profile.target_count):
				resolved.append(pool.pick_random())
				
		Enums.Target.REPEAT:
			var choice = pool.pick_random()
			for i in range(profile.target_count):
				resolved.append(choice)
		
		Enums.Target.CHAIN:
			var current_target = pool.pick_random()
			resolved.append(current_target)
			
			for i in range(profile.target_count - 1):
				var next_candidates = all_living_slots.filter(func(slot): return slot != current_target)
				if next_candidates.is_empty():
					break
				current_target = next_candidates.pick_random()
				resolved.append(current_target)
		
		Enums.Target.CLEAVE:
			var primary = pool.pick_random()
			resolved.append(primary)
			if profile.target_count > 1:
				var neighbors = find_neighbors(primary, all_living_slots)
				neighbors.shuffle()
				var extra_hits = clampi(profile.target_count - 1, 0, neighbors.size())
				for i in range(extra_hits):
					resolved.append(neighbors[i])
					
	if source_slot.hero:
		for b in source_slot.hero.active_passives:
			resolved = b.modify_targets("modify_attacker_final_targets", resolved, source_slot, pool)
				
	return resolved


## Horizontal Proximity Tool
static func find_neighbors(primary: HeroSlot, pool: Array[HeroSlot]) -> Array[HeroSlot]:
	var neighbors: Array[HeroSlot] = []
	var p_idx = primary.index
	var is_p_front = (p_idx <= 1)
	
	for slot in pool:
		if slot == primary: continue
		if is_p_front == (slot.index <= 1):
			if abs(slot.index - p_idx) == 1:
				neighbors.append(slot)
	return neighbors
