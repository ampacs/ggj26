extends Node

@export var box: HBoxContainer
@export var viewports: Array[SubViewport]
@export var world: World3D
@onready var continue_button: TextureButton = $continue

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	continue_button.visible = false
	if len(viewports) == 0:
		return

	world = viewports[0].world_3d
	for viewport in viewports:
		viewport.world_3d = world

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
