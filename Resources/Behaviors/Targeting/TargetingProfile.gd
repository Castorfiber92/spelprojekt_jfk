extends Resource
class_name TargetingProfile

@export var target_team: Enums.Team
@export var allow_self: bool = false
@export var target_type: Enums.Target
@export var target_count: int = 1
## 0 = Use Hero's Range Stat (or Self), 1 = Frontline, 2 = Backline, 3 = Any
## 0 is only self when target_team is set to self
@export_range(0, 3) var range: int = 0
