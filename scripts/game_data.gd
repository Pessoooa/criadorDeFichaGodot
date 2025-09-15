# res://scripts/game_data.gd
extends Node
class_name GameData

# Cada chave tem "atributos" com modificadores (inteiros)
const CLASSES := {
	"Guerreiro": {"atributos": {"força": 2, "constituição": 1}},
	"Mago":     {"atributos": {"inteligência": 3, "sabedoria": 1}},
	"Ladino":   {"atributos": {"destreza": 2, "carisma": 1}}
}

const RACES := {
	"Humano": {"atributos": {"força": 1, "destreza": 1}},
	"Elfo":   {"atributos": {"destreza": 2, "inteligência": 1}},
	"Anão":   {"atributos": {"constituição": 2, "força": 1}}
}

const ORIGINS := {
	"Cidade":   {"atributos": {}},
	"Campo":    {"atributos": {"constituição": 1}},
	"Nobre":    {"atributos": {"carisma": 1}}
}

const GODS := {
	"Deus do Fogo": {"atributos": {}},
	"Deusa da Lua": {"atributos": {"sabedoria": 1}}
}
