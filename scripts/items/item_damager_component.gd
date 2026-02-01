class_name ItemDamagerComponent extends ItemComponent

@export var hiddenTimeBeforeReset: float = 3.
@export var disappearOnGroundTouch: bool = true

@export_group("Knockback")
@export_range(0.0, 200.0, 0.5) var knockback_impulse: float = 200.0
@export_range(0.0, 200.0, 0.5) var knockback_upward_impulse: float = 20.0

@export var item: Item
@export var rigidbody: RigidBody3D
@export var collider: CollisionShape3D
@export var view: Node3D

@onready var smack_sfx: AudioStreamPlayer = $"../../smackSfx"

signal onDestroyed

var originalPosition: Vector3

var isThrown: bool
var throwerPlayer: PlayerController

var resetMoment: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rigidbody.connect("body_entered", _on_body_entered)

	originalPosition = item.global_position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var now := Time.get_unix_time_from_system()
	if now >= resetMoment:
		_reset()

func _on_body_entered(body: Node) -> void:
	if !isThrown:
		return

	if body is PlayerController:
		var playerController: PlayerController = body
		if playerController != throwerPlayer:
			if knockback_impulse > 0.0:
				var from_pos: Vector3 = item.global_position
				var to_pos: Vector3 = playerController.global_position
				var push_dir: Vector3 = (to_pos - from_pos)
				push_dir.y = 0.0
				if push_dir.length_squared() < 0.0001:
					push_dir = -rigidbody.linear_velocity
					push_dir.y = 0.0
				if push_dir.length_squared() > 0.0001:
					push_dir = push_dir.normalized()
					var impulse := push_dir * knockback_impulse + Vector3.UP * knockback_upward_impulse
					playerController.apply_central_impulse(impulse)

			playerController.stun()

			var playerMaskActorComponent: ActorMaskEquipperComponent = playerController.actor.get_component(ActorMaskEquipperComponent)
			if playerMaskActorComponent != null:
				playerMaskActorComponent.drop()

	var itemThrowableComponent: ItemThrowableComponent = item.get_component(ItemThrowableComponent)
	if itemThrowableComponent != null:
		itemThrowableComponent.land()

	smack_sfx.play()
	_disable()
	resetMoment = Time.get_unix_time_from_system() + hiddenTimeBeforeReset
	onDestroyed.emit()

func _enable() -> void:
	collider.set_disabled(false)
	view.visible = true
	rigidbody.freeze = false

func _disable() -> void:
	collider.set_disabled(true)
	view.visible = false
	rigidbody.freeze = true
	rigidbody.linear_velocity = Vector3.ZERO

func _reset() -> void:
	var now := Time.get_unix_time_from_system()
	if now < resetMoment:
		return

	resetMoment = INF
	item.global_position = originalPosition
	isThrown = false
	throwerPlayer = null
	_enable()

func start_throw(throwerPlayer: PlayerController) -> void:
	isThrown = true
	self.throwerPlayer = throwerPlayer
