class_name EconomyData
extends RefCounted

const BUY_COST_BY_TIER: Dictionary[Enums.HeroTier, int] = {
	Enums.HeroTier.BRONZE: 2,
	Enums.HeroTier.SILVER: 4,
	Enums.HeroTier.GOLD: 6,
	Enums.HeroTier.LEGENDARY: 12
}

const SELL_REFUND_BY_TIER: Dictionary[Enums.HeroTier, int] = {
	Enums.HeroTier.BRONZE: 1,
	Enums.HeroTier.SILVER: 2,
	Enums.HeroTier.GOLD: 3,
	Enums.HeroTier.LEGENDARY: 6
}

static func get_buy_cost(tier: Enums.HeroTier, base_cost: int = 2) -> int:
	return BUY_COST_BY_TIER.get(tier, base_cost)

static func get_sell_refund(tier: Enums.HeroTier) -> int:
	return SELL_REFUND_BY_TIER.get(tier, 1)
