# res://scripts/MainMenu.gd
extends Control

func _ready():
	$VBoxContainer/BtnCreate.pressed.connect(_on_btn_create_pressed)
	$VBoxContainer/BtnQuit.pressed.connect(_on_btn_quit_pressed)

func _on_btn_create_pressed():
	# Godot 4
	get_tree().change_scene_to_file("res://scenes/CharacterCreation.tscn")
	# Se Godot 3, use: get_tree().change_scene("res://scenes/CharacterCreation.tscn")

func _on_btn_quit_pressed():
	get_tree().quit()
