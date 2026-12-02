extends Resource
class_name HeroGrowthData

@export_category("Stat Growth Profiles")
## Base flat increases per level
@export var hp_per_tier: int = 1
@export var damage_per_tier: int = 1
@export var speed_per_tier: int = 1
@export var crit_chance_per_tier: float = 0.05

@export_category("Unlockable Milestones")
## A dictionary mapping specific levels to custom scripts or behavior modifications
## Example: { SILVER: BehaviorDataResource, GOLD: BehaviorDataResource }
## We'll keep most of these changes to the behavior themselves, e.g. the level scaling is done there
## This is more for if we want to add another ability or unlock something new.
@export var ability_unlocks: Dictionary[Enums.HeroTier, BehaviorData] = {}
@export var new_range: Dictionary[Enums.HeroTier, int] = {}
	
func get_stat_upgrade(stat_type : Enums.StatType, old_tier : Enums.HeroTier = Enums.HeroTier.BRONZE, new_tier : Enums.HeroTier = Enums.HeroTier.BRONZE) -> Variant:
	var tier_steps: int = maxi(0, new_tier - old_tier)
	match stat_type:
		Enums.StatType.DAMAGE:
			return damage_per_tier * tier_steps
		Enums.StatType.SPEED:
			return speed_per_tier * tier_steps
		Enums.StatType.HP:
			return hp_per_tier * tier_steps
		Enums.StatType.RANGE:
			for tier in range(new_tier, old_tier, -1):
				if new_range.has(tier):
					return new_range[tier]
			return null
		Enums.StatType.CRIT:
			return crit_chance_per_tier * tier_steps
	return damage_per_tier
