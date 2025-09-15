# res://scripts/CharacterSheet.gd
extends Control

@onready var NameLabel = $VBoxContainer/NameLabel
@onready var AttrVBox = $VBoxContainer/AttrVBox
@onready var ExportBtn = $VBoxContainer/HBoxContainer/ExportBtn
@onready var BackBtn = $VBoxContainer/HBoxContainer/BackBtn

func _ready():
	_export_fill()
	ExportBtn.pressed.connect(_on_export_pressed)
	BackBtn.pressed.connect(_on_back_pressed)

func _export_fill():
	var p = GlobalState.current_character
	if not p or p.empty():
		NameLabel.text = "Nenhum personagem"
		return
	NameLabel.text = "Ficha — %s" % p.get("nome","(sem nome)")
	
	# limpa AttrVBox
	for child in AttrVBox.get_children():
		child.queue_free()
	
	# cria HBox para cada atributo
	for key in p["atributos"].keys():
		var h = HBoxContainer.new()
		var lnome = Label.new()
		lnome.text = "%s:" % key.capitalize()
		lnome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lval = Label.new()
		lval.text = str(p["atributos"][key])
		h.add_child(lnome)
		h.add_child(lval)
		AttrVBox.add_child(h)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/CharacterCreation.tscn")

func _on_export_pressed():
	var p = GlobalState.current_character
	if not p or p.empty():
		print("Sem personagem para exportar.")
		return

	var html_path = _export_to_html(p)
	var pdf_path = "user://ficha_%s.pdf" % p["nome"].replace(" ", "_")

	# tenta converter com wkhtmltopdf
	var args = [html_path, pdf_path]
	var output: Array = []
	var exit_code: int = OS.execute("wkhtmltopdf", args, output, true)

	if exit_code == 0:
		_show_popup("PDF gerado: %s" % pdf_path)
	else:
		_show_popup("HTML salvo em: %s\nConversão automática falhou. Abra o HTML no navegador e use 'Imprimir → Salvar como PDF' ou instale wkhtmltopdf.\nSaída do comando:\n%s" % [html_path, "\n".join(output)])

func _export_to_html(p: Dictionary) -> String:
	var html_path = "user://ficha_%s.html" % p["nome"].replace(" ", "_")
	var f = FileAccess.open(html_path, FileAccess.WRITE)
	
	var html = "<!doctype html><html><head><meta charset='utf-8'><title>Ficha %s</title>" % p["nome"]
	html += "<style>body{font-family: Arial, sans-serif; margin:20px;} h1{font-size:24px;} ul{list-style:none;padding:0;} li{margin:6px 0;}</style></head><body>"
	html += "<h1>Ficha de %s</h1>" % p["nome"]
	html += "<p><strong>Classe:</strong> %s<br><strong>Raça:</strong> %s<br><strong>Origem:</strong> %s<br><strong>Deus:</strong> %s</p>" % [p["classe"], p["raca"], p["origem"], p["deus"]]
	html += "<h2>Atributos</h2><ul>"
	for k in p["atributos"].keys():
		html += "<li><strong>%s:</strong> %s</li>" % [k.capitalize(), p["atributos"][k]]
	html += "</ul></body></html>"

	f.store_string(html)
	f.close()
	return html_path

func _show_popup(text: String):
	# simples Label temporário no topo — você pode criar uma Popup real na cena
	print(text)
	
	var dlg = ConfirmationDialog.new()
	dlg.get_ok().text = "OK"
	dlg.dialog_text = text
	add_child(dlg)
	dlg.popup_centered()
