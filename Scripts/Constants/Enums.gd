class_name Enums
enum Team {FRIEND, ENEMY, SELF}
enum Faction { PLAYER, OPPONENT }
enum Target {
	SINGLE,    # Picks exactly N random individual targets from the pool according to settings
	REPEAT,    # Picks exactly 1 random target, and then strikes it according to target count (fury swipes)
	MULTI,     # Picks a primary target, then another (this CAN target the same target)
	CHAIN,     # Picks a primary target, then jumps around randomly without striking the immediate previous target
	CLEAVE,    # Picks adjacent targets according to our rules and strikes all instantly
	ALL        # Hits every single valid hero in the pool unconditionally
}
enum Tribe {CRITTER, ORC, UNDEAD, GNOME, NEUTRAL}
static var Tribe_MAP = {
	"critter": Tribe.CRITTER,
	"orc": Tribe.ORC,
	"undead": Tribe.UNDEAD,
	"gnome": Tribe.GNOME,
	"neutral": Tribe.NEUTRAL
}
enum HeroTier { BRONZE, SILVER, GOLD, LEGENDARY }
static func get_tier_string(tier : Enums.HeroTier) -> String:
	return HeroTier.keys()[tier].capitalize()
enum StatusType {
	NEUTRAL,
	BURN,
	FREEZE,
	POISON,
	CURSE,
	ARMOR,
	COUNTERATTACK,
	MULTICAST
}

enum EffectType { DAMAGE, HEAL }
enum StatType {
	SPEED,
	RANGE,
	DAMAGE,
	HP,
	CRIT
}
enum CombatPhase {IDLE, 
	PRE_TURN,      # Buffs ticking down, "Start of turn" abilities
	SELECT_ACTION, # AI choosing or Player clicking
	FIND_TARGETS,  # Validation
	BEFORE_ACT,    # Last chance to interrupt/stun
	EXECUTE,       # The actual animation/damage
	AFTER_ACT,     # "On kill" effects, follow-up attacks
	POST_TURN      # Cleanup
	}

enum TriggerEvent {
	DEFAULT,
	ON_EXECUTE_ACTION,
	ON_START_OF_BATTLE,
	ON_TURN_START,
	ON_TURN_END,
	ON_ATTACK,
	ON_DAMAGE_DEALT,
	ON_DAMAGE_TAKEN,
	ON_BEFORE_DEATH,
	ON_DEATH,
	ON_ANY_DEATH,
	ON_ROUND_END
}

# Helper mapping function to convert Enums to strings for method calling
const TRIGGER_STRINGS = {
	TriggerEvent.ON_EXECUTE_ACTION: "on_execute_action",
	TriggerEvent.ON_START_OF_BATTLE: "on_start_of_battle",
	TriggerEvent.ON_TURN_START: "on_turn_start",
	TriggerEvent.ON_TURN_END: "on_turn_end",
	TriggerEvent.ON_ATTACK: "on_attack",
	TriggerEvent.ON_DAMAGE_DEALT: "on_damage_dealt",
	TriggerEvent.ON_DAMAGE_TAKEN: "on_damage_taken",
	TriggerEvent.ON_DEATH: "on_death",
	TriggerEvent.ON_ANY_DEATH: "on_any_death",
	TriggerEvent.ON_ROUND_END: "on_round_end"
}
