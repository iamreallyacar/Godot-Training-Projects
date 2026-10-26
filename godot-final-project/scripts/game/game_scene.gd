extends BaseGameScene
class_name GameScene

# Wires the Game Scene's parts together, gives this computer's player their controls and camera, then starts the session.
# Everything else lives in the child nodes: Maps, ActionSystem, Slots and Session

@onready var slots: Slots = $Slots
@onready var session: Session = $Session


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time, after all of its children
func _ready() -> void:
	# Set up common subsystems and listeners
	_setup_subsystems()

	# Start last, so the first characters spawned already get their controls
	session.start()
