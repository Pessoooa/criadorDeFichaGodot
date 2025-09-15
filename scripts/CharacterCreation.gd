# res://scripts/CharacterCreation.gd
extends Node

@onready var NomeInput = $VBoxContainer/HBoxContainer/LineEdit  # ajuste caminho para seu layout
# Ajuste caminhos se seu layout tem HBoxContainers separados:
@onready var ClasseOption = $VBoxContainer/ClasseOption
@onready var RacaOption = $VBoxContainer/RacaOption
@onready var OrigemOption = $VBoxContainer/OrigemOption
@onready var DeusOption = $VBoxContainer/DeusOption
@onready var RollCheckbox = $VBoxContainer/RollRandomCheckbox
@onready var GerarBtn = $VBoxContainer/GerarBtn

var DATA = preload("res://scripts/game_data.gd")

func _ready():
	_populate_options()
	GerarBtn.pressed.connect(_on_gerar_pressed)

func _populate_options():
	# Limpa e popula OptionButtons
	ClasseOption.clear()
	for c in DATA.CLASSES.keys():
		ClasseOption.add_item(c)
	
	RacaOption.clear()
	for r in DATA.RACES.keys():
		RacaOption.add_item(r)
	
	OrigemOption.clear()
	for o in DATA.ORIGINS.keys():
		OrigemOption.add_item(o)
	
	DeusOption.clear()
	for d in DATA.GODS.keys():
		DeusOption.add_item(d)

func _on_gerar_pressed():
	var personagem := {}
	personagem["nome"]   = NomeInput.text.strip()
	# Pegar texto selecionado no OptionButton — método get_selected_id() funciona em Godot 4
	var id = ClasseOption.get_selected_id()
	personagem["classe"] = ClasseOption.get_item_text(id) if id >= 0 else ""
	id = RacaOption.get_selected_id()
	personagem["raca"]   = RacaOption.get_item_text(id) if id >= 0 else ""
	id = OrigemOption.get_selected_id()
	personagem["origem"] = OrigemOption.get_item_text(id) if id >= 0 else ""
	id = DeusOption.get_selected_id()
	personagem["deus"]   = DeusOption.get_item_text(id) if id >= 0 else ""
	
	# Calcular atributos (base + modificadores). Se checkbox marcado, usa rolagem "3d6" simplificada
	personagem["atributos"] = calcular_atributos(personagem, RollCheckbox.pressed)
	
	# Guarda no singleton e muda de cena
	GlobalState.current_character = personagem
	get_tree().change_scene_to_file("res://scenes/CharacterSheet.tscn")

func calcular_atributos(p : Dictionary, usar_rolagem: bool) -> Dictionary:
	# base 10 em cada atributo (protótipo)
	var base := {
		"força": 10, "destreza": 10, "constituição": 10,
		"inteligência": 10, "sabedoria": 10, "carisma": 10
	}
	# se usar rolagem, faça uma rolagem simples (3d6 distribuído)
	if usar_rolagem:
		for k in base.keys():
			base[k] = _rolagem_3d6() + 6  # exemplo: 3..18 + 6 -> adapta conforme quiser
	
	# aplicar modificadores da classe
	var cdata = DATA.CLASSES.get(p.get("classe",""), null)
	if cdata:
		for mod_key in cdata["atributos"].keys():
			base[mod_key] = base.get(mod_key,10) + int(cdata["atributos"][mod_key])
	# aplicar modificadores da raça
	var rdata = DATA.RACES.get(p.get("raca",""), null)
	if rdata:
		for mod_key in rdata["atributos"].keys():
			base[mod_key] = base.get(mod_key,10) + int(rdata["atributos"][mod_key])

	# origem e deus podem também alterar atributos (se você adicionar)
	var odata = DATA.ORIGINS.get(p.get("origem",""), null)
	if odata and odata.has("atributos"):
		for mod_key in odata["atributos"].keys():
			base[mod_key] = base.get(mod_key,10) + int(odata["atributos"][mod_key])
	var gdata = DATA.GODS.get(p.get("deus",""), null)
	if gdata and gdata.has("atributos"):
		for mod_key in gdata["atributos"].keys():
			base[mod_key] = base.get(mod_key,10) + int(gdata["atributos"][mod_key])
	
	return base

func _rolagem_3d6() -> int:
	var total = 0
	for i in 3:
		total += randi() % 6 + 1
	return total
