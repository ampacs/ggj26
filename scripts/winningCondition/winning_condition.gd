extends Node

@onready var final_game_menu := $FinalGameMenu as Control
@onready var quit_button := $FinalGameMenu/VBoxContainer/Quit as TextureButton
@onready var winner_player_label := $FinalGameMenu/Control/Label as Label
@onready var restart_button:= $FinalGameMenu/VBoxContainer/Restart as TextureButton
@onready var victory_sfx:= $victorySfx as AudioStreamPlayer

signal toggle_panel_visibility

@onready var end_game_panels := {
	"player1": $"../GameView/HBoxContainer/SubViewportContainer/SubViewport/Panel" as Control,
	"player2": $"../GameView/HBoxContainer/SubViewportContainer2/SubViewport/Panel" as Control
}

@onready var player1EndGame = $"../GameView/HBoxContainer/SubViewportContainer/SubViewport/Panel" as Control
@onready var player2EndGame = $"../GameView/HBoxContainer/SubViewportContainer2/SubViewport/Panel" as Control

@onready var player1EndgameView := {
	"win": $"../GameView/HBoxContainer/SubViewportContainer/SubViewport/Panel/winner" as TextureRect,
	"lose": $"../GameView/HBoxContainer/SubViewportContainer/SubViewport/Panel/lose" as TextureRect
}

@onready var player2EndgameView := {
	"win": $"../GameView/HBoxContainer/SubViewportContainer2/SubViewport/Panel/winner" as TextureRect,
	"lose": $"../GameView/HBoxContainer/SubViewportContainer2/SubViewport/Panel/lose" as TextureRect
}

@onready var continue_button: TextureButton = $"../GameView/continue"

func _on_winning_area_game_won(playerId: String) -> void:
	self.victory_sfx.play()	
	
	var t: TextureRect
	if playerId == "player1":
		player1EndGame.visible = true
		player2EndGame.visible = true
		t = player1EndgameView["win"]
		t.visible = true
		t = player1EndgameView["lose"]
		t.visible = false
		t = player2EndgameView["win"]
		t.visible = false
		t = player2EndgameView["lose"]
		t.visible = true
	else:
		player1EndGame.visible = true
		player2EndGame.visible = true
		t = player1EndgameView["win"]
		t.visible = false
		t = player1EndgameView["lose"]
		t.visible = true
		t = player2EndgameView["win"]
		t.visible = true
		t = player2EndgameView["lose"]
		t.visible = false
		
	continue_button.visible = true
	continue_button.grab_focus()
