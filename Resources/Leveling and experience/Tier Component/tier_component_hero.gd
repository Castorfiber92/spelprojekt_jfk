extends Node
class_name HeroTierComponent

signal tiered_up(hero_tiering_up : Hero, new_tier: Enums.HeroTier)

@export var growth_blueprint: HeroGrowthData
var parent_hero: Hero
var current_tier: Enums.HeroTier

func setup(p_hero: Hero, starting_tier: int = -1) -> void:
	parent_hero = p_hero
	growth_blueprint = p_hero.hero_data.growth_data
	current_tier = p_hero.hero_data.base_tier
	if starting_tier > current_tier:
		set_tier(starting_tier as Enums.HeroTier)
		
#--------Shop functionality-------#
func can_merge_with(other_hero: HeroData, other_tier: Enums.HeroTier) -> bool:
	if parent_hero.hero_data.name != other_hero.name:
		return false
	if current_tier != other_tier:
		return false
	return not is_max_tier()

func is_max_tier() -> bool:
	if current_tier >= Enums.HeroTier.LEGENDARY:
		return true
	if current_tier == Enums.HeroTier.GOLD and not parent_hero.hero_data.is_legendary_eligible:
		return true
	return false

func advance_tier() -> void:
	if not growth_blueprint or not parent_hero:
		printerr("Tier up failed. Growth or hero data missing during setup.")
	# If it is max tier, we do nothing
	if is_max_tier():
		return
		
	set_tier(current_tier + 1)

func set_tier(new_tier: Enums.HeroTier) -> void:
	if new_tier <= current_tier or is_max_tier():
		return

	var old_tier: Enums.HeroTier = current_tier
	current_tier = new_tier
	
	# 1. Apply stat upgrades across the tier gap
	var stats_to_upgrade := [Enums.StatType.HP, Enums.StatType.DAMAGE, Enums.StatType.SPEED, Enums.StatType.CRIT]
	for stat in stats_to_upgrade:
		var amount = growth_blueprint.get_stat_upgrade(stat, old_tier, new_tier)
		parent_hero.runtime_base_stats[stat] += amount
		if stat == Enums.StatType.HP:
			parent_hero.current_hp += amount
			
	# 2. Check every tier from (old_tier + 1) up to new_tier for ability unlocks
	for tier in range(old_tier + 1, new_tier + 1):
		if growth_blueprint.ability_unlocks.has(tier):
			parent_hero.learn_behavior(growth_blueprint.ability_unlocks[tier])
			
	# 3. Apply range override if any crossed tier had a new range
	var new_range_value = growth_blueprint.get_stat_upgrade(Enums.StatType.RANGE, old_tier, new_tier)
	if new_range_value != null:
		parent_hero.runtime_base_stats[Enums.StatType.RANGE] = new_range_value
		
	if current_tier == Enums.HeroTier.LEGENDARY:
		trigger_legendary_cosmetic_fanfare()
	
	# 4. Fire Custom Script Hooks unique to this hero configuration
	# The comment is just a reminder if we want to implement something like this
	tiered_up.emit(parent_hero, current_tier)


func trigger_legendary_cosmetic_fanfare() -> void:
	# Just placeholder, might not even use, shop UI layer will read current_tier to play animations later
	print("!!! %s HAS TRANSCENDED TO LEGENDARY STATUS !!!" % name)
	
