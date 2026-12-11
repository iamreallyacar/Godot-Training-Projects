class_name MultiPeerHarness
extends RefCounted

class PeerRecord:
	var network: NetworkSession
	var transport: FakeTransport
	var view: GameView = null
	var outcomes: Array[ActionOutcome] = []
	var notices: Array[SessionNotice] = []

var catalog: DungeonCatalog
var clock: FakeClock = FakeClock.new()
var host_world: WorldState
var host: PeerRecord
var clients: Array[PeerRecord] = []
var pump_rounds: int = 8


func _init(p_catalog: DungeonCatalog) -> void:
	catalog = p_catalog
	host_world = WorldState.new()
	var host_rules := RulesEngine.new(catalog, host_world)
	var host_transport := FakeTransport.new()
	host = PeerRecord.new()
	host.transport = host_transport
	host.network = NetworkSession.new(host_rules, host_transport, clock)


func make_client() -> PeerRecord:
	var transport := FakeTransport.new(host.transport)
	var client_rules := RulesEngine.new(catalog, WorldState.new())
	var record := PeerRecord.new()
	record.transport = transport
	record.network = NetworkSession.new(client_rules, transport, clock)
	clients.append(record)
	return record


func attach_view(record: PeerRecord) -> GameView:
	var view := GameView.new(catalog, record.network)
	record.view = view
	return view


func pump() -> void:
	for _round_index: int in pump_rounds:
		_service(host)
		for client: PeerRecord in clients:
			_service(client)


func clear_records() -> void:
	host.outcomes.clear()
	host.notices.clear()
	for client: PeerRecord in clients:
		client.outcomes.clear()
		client.notices.clear()


func all_records() -> Array[PeerRecord]:
	var records: Array[PeerRecord] = [host]
	records.append_array(clients)
	return records


func _service(record: PeerRecord) -> void:
	if record.view != null:
		record.view.poll_session()
	else:
		record.outcomes.append_array(record.network.poll_updates())
		record.notices.append_array(record.network.poll_notices())
