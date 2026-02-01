class_name ItemThrowableComponent extends ItemComponent

@export var trail: TrailRenderer

func _ready() -> void:
	trail.is_emitting = false;

func throw() -> void:
	trail.is_emitting = true;

func land() -> void:
	trail.is_emitting = false;
