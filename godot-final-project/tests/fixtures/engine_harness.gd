class_name EngineHarness
extends RefCounted

var catalog: DungeonCatalog
var world: WorldState
var rules: RulesEngine
var network: NetworkSession


func _init(p_catalog: DungeonCatalog) -> void:
	catalog = p_catalog
	world = WorldState.new()
	rules = RulesEngine.new(catalog, world)
	network = NetworkSession.new(rules, FakeTransport.new(), FakeClock.new())
