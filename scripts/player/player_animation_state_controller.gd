class_name PlayerAnimationStateController extends Node

@export_group("References")
@export var playerController: PlayerController
@export var collider: CollisionShape3D
@export var rigidbody: RigidBody3D
@export var view: Node3D
@export var mesh: Node3D

@export_group("")
@export var movingRotationSpeed: float = 30.
@export var jumpingRotationSpeed: float = 50.
@export var viewPositionAdjustmentSpeed: float = 10
@export var throwingAnimationTime: float = 0.25

var currentAnimationState: AnimationState = AnimationState.MOVING
var currentRotationSpeed: float

var bounds: AABB
var previousPosition: Vector3

var currentBounds: AABB
var currentRotationState: RotationState = RotationState.UP

var originalMeshRotation: Quaternion
var currentTargetMeshRotation: Quaternion

var targetViewPosition: Vector3
var targetViewLookPosition: Vector3

var isGrabbing: bool

var throwStartLookRotation: Quaternion
var throwStartTime: float
var throwEndTime: float

var height: float
var radius: float
var scale: Vector3

enum AnimationState {
	MOVING,
	JUMPING,
	GRABBING,
	THROWING
}

enum RotationState {
	UP,
	FRONT,
	INVERTED,
	BACK
}

func _get_look_direction() -> Vector3:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		return -camera.global_transform.basis.z
	if playerController != null:
		return -playerController.global_transform.basis.z
	return Vector3.FORWARD

func _ready() -> void:
	var shape: CapsuleShape3D = collider.get_shape()

	var origin := collider.position
	origin.y -= shape.height / 2.
	# origin += -collider.basis.z * shape.radius - collider.basis.x * shape.radius
	origin += -collider.basis.z * shape.height / 2. - collider.basis.x * shape.height / 2.
	# var size := origin + collider.basis.z * shape.radius * 2. + collider.basis.x * shape.radius * 2. + collider.basis.y * shape.height
	var size := collider.basis.z * shape.height + collider.basis.x * shape.height + collider.basis.y * shape.height

	height = shape.height
	radius = shape.radius
	scale = mesh.scale

	bounds = AABB(origin, size)
	currentBounds = AABB(origin, size)

	previousPosition = rigidbody.global_position
	originalMeshRotation = Quaternion(mesh.basis)
	currentTargetMeshRotation = Quaternion(mesh.basis)

func _process(delta: float) -> void:
	var currentPosition := rigidbody.global_position
	var displacement := currentPosition - previousPosition
	displacement.y = 0.

	view.global_position -= displacement

	self._handleAnimationState(currentPosition, delta)

	if view.global_position.distance_squared_to(targetViewPosition) < 0.01:
		view.global_position = targetViewPosition
	else:
		view.global_position = view.global_position.move_toward(targetViewPosition, viewPositionAdjustmentSpeed * delta)

	var currentRotation := Quaternion(mesh.basis.orthonormalized())
	if currentRotation.dot(currentTargetMeshRotation) > 0.98:
		currentRotation = currentTargetMeshRotation
	else:
		currentRotation = currentRotation.slerp(currentTargetMeshRotation, currentRotationSpeed * delta)
	mesh.basis = Basis(currentRotation)

	if view.global_position.distance_squared_to(targetViewLookPosition) > 0.01:
		view.look_at(targetViewLookPosition, Vector3.UP, true)

	previousPosition = currentPosition

func _handleAnimationState(currentPosition: Vector3, delta: float) -> void:
	var now := Time.get_unix_time_from_system()
	if now < throwEndTime:
		currentAnimationState = AnimationState.THROWING
		currentRotationSpeed = jumpingRotationSpeed
	elif playerController.is_grounded:
		if isGrabbing:
			currentAnimationState = AnimationState.GRABBING
			currentRotationSpeed = movingRotationSpeed
		else:
			currentAnimationState = AnimationState.MOVING
			currentRotationSpeed = movingRotationSpeed
	else:
		currentAnimationState = AnimationState.JUMPING
		currentRotationSpeed = jumpingRotationSpeed

	match currentAnimationState:
		AnimationState.MOVING:
			_handleMovingAnimationState(currentPosition)

			targetViewLookPosition = rigidbody.global_transform.origin
			targetViewLookPosition.y = view.global_position.y
		AnimationState.JUMPING:
			currentRotationState = RotationState.UP
			currentTargetMeshRotation = originalMeshRotation
			mesh.position.y = .0

			targetViewPosition = rigidbody.global_position

			var lookDirection := self._get_look_direction()
			targetViewLookPosition = view.global_position + project_on_plane(lookDirection, Vector3.UP) * 10.
		AnimationState.GRABBING:
			currentRotationState = RotationState.UP
			currentTargetMeshRotation = originalMeshRotation
			mesh.position.y = .0

			targetViewPosition = currentPosition

			var displacement := currentPosition - view.global_position
			if displacement.length_squared() > 0.001:
				var displacementDirection := displacement.normalized()
				targetViewLookPosition = view.global_position + project_on_plane(displacementDirection, Vector3.UP) * 10.
		AnimationState.THROWING:
			currentRotationState = RotationState.UP
			mesh.position.y = .0

			targetViewPosition = rigidbody.global_position

			var lookDirection := self._get_look_direction()
			targetViewLookPosition = view.global_position + project_on_plane(lookDirection, Vector3.UP) * 10.

			var t: float = min((throwEndTime - now) / (throwEndTime - throwStartTime), 1.)
			var angle: float = lerp(.0, 2. * PI, t)
			currentTargetMeshRotation = throwStartLookRotation * Quaternion(Vector3.UP, angle)

func _handleMovingAnimationState(currentPosition: Vector3) -> void:
	var displacementDirection := (currentPosition - view.global_position).normalized()

	var b := AABB(currentBounds.position + view.global_position + displacementDirection * currentBounds.size / 2., currentBounds.size)
	if b.has_point(currentPosition + Vector3.UP * 0.1):
		return

	match currentRotationState:
		RotationState.UP:
			currentTargetMeshRotation = originalMeshRotation * Quaternion(Vector3.RIGHT, deg_to_rad(90.))
			mesh.position.y += radius * .75

			view.global_position = rigidbody.global_position - displacementDirection * height / 4.

			currentRotationState = RotationState.FRONT
		RotationState.FRONT:
			currentTargetMeshRotation = originalMeshRotation * Quaternion(Vector3.RIGHT, deg_to_rad(180.))
			mesh.position.y += -radius * .75 + height

			view.global_position = rigidbody.global_position

			currentRotationState = RotationState.INVERTED
		RotationState.INVERTED:
			currentTargetMeshRotation = originalMeshRotation * Quaternion(Vector3.RIGHT, deg_to_rad(270.))
			mesh.position.y += -height + radius

			view.global_position = rigidbody.global_position

			currentRotationState = RotationState.BACK
		RotationState.BACK:
			currentTargetMeshRotation = originalMeshRotation
			mesh.position.y += -radius

			view.global_position = rigidbody.global_position

			currentRotationState = RotationState.UP
	currentTargetMeshRotation = currentTargetMeshRotation.normalized()
	targetViewPosition = view.global_position

func setGrabbingState(isGrabbing: bool) -> void:
	self.isGrabbing = isGrabbing

func triggerThrowingState() -> void:
	var throwStartLookDirection := project_on_plane(self._get_look_direction(), Vector3.UP) * 10.
	throwStartLookRotation = Quaternion(Transform3D.IDENTITY.looking_at(throwStartLookDirection, Vector3.UP, true).basis)

	throwStartTime = Time.get_unix_time_from_system()
	throwEndTime = throwStartTime + throwingAnimationTime

static func project_on_plane(vector: Vector3, surface_normal: Vector3) -> Vector3:
	var axis1 := vector.cross(surface_normal).normalized()
	var axis2 := axis1.cross(-surface_normal).normalized()

	return vector.project(axis1) + vector.project(axis2)
