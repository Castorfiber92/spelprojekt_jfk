extends Resource
class_name MapEvent

enum EventType { COMBAT, TAVERN, SHOP, ENCOUNTER, BOSS }
const EVENT_TILE_COORDS: Dictionary[EventType, Vector2i] = {
	EventType.COMBAT: Vector2i(4, 0),
	EventType.TAVERN: Vector2i(2, 0),
	EventType.SHOP: Vector2i(3, 0),
	EventType.ENCOUNTER: Vector2i(5, 0),
	EventType.BOSS: Vector2i(4, 0)
}

@export var type: EventType
var visited: bool = false
var unique_id: int = 0

# Update this variable/function for each event to a specific tile/graphic, rn we do nothing
@export_group("Tile Visuals")
@export var cleared_tile_coords: Vector2i = Vector2i(1, 0)

func get_active_tile_coords() -> Vector2i:
	return EVENT_TILE_COORDS.get(type, Vector2i(0, 0))
	
func trigger_interaction(player_node: Node) -> void:
	# Virtual method: overridden by specific sub-classes
	visited = true
	GameEvents.map_event_triggered.emit(self)
