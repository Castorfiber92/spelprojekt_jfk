extends RefCounted
class_name ShopItem

var data : PurchaseableData
var current_tier : Enums.HeroTier
#var current_cost : int

func _init(_data: PurchaseableData, _tier: Enums.HeroTier = Enums.HeroTier.BRONZE) -> void:
	data = _data
	if _data is HeroData:
		current_tier = _tier 


func get_tier() -> Enums.HeroTier:
	return current_tier
