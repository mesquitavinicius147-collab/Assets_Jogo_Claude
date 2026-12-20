extends Control
##============================================================================
## LOJA DO MERCADOR  —  comprar e vender, no mesmo visual dos outros menus.
##============================================================================
## Poções e comida voltam todo dia. Equipamento exclusivo é compra única:
## depois de levado, o ícone fica escurecido com o contador em 0/1.
##============================================================================

const SlotItem = preload("res://scripts/slot_item.gd")
const PainelDourado = preload("res://scripts/painel_dourado.gd")

signal fechado()

const C_VEU := Color(0.030, 0.020, 0.012, 0.80)
const C_PAINEL := Color(0.125, 0.082, 0.050, 0.99)
const C_SUB := Color(0.200, 0.137, 0.086)
const C_BORDA := Color(0.84, 0.66, 0.28)
const C_BORDA_FINA := Color(0.42, 0.34, 0.16)
const C_TEXTO := Color(0.98, 0.95, 0.88)
const C_SUAVE := Color(0.82, 0.73, 0.57)
const C_DESTAQUE := Color(1.00, 0.88, 0.54)
const C_OURO := Color(1.00, 0.88, 0.54)
const C_VERDE := Color(0.55, 0.85, 0.58)

const COLS := 5
const LINHAS := 3
const TAM := 66

var _aba: String = "comprar"
var _grade: GridContainer
var _slots: Array = []
var _rotulos: Array = []       # contador embaixo de cada slot
var _moedas: Label
var _bt_comprar: Button
var _bt_vender: Button
var _detalhe: PanelContainer
var _captura: Control
var _item: String = ""
var _lista: Array = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_construir()


# ------------------------------------------------------------- utilitários
func _caixa(cor: Color, raio: int = 5, borda: Color = C_BORDA_FINA, lb: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.set_content_margin_all(10)
	if lb > 0:
		s.set_border_width_all(lb)
		s.border_color = borda
	return s


func _txt(t: String, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	return l


func _bt(t: String, cb: Callable, tam: int = 14, cor: Color = C_TEXTO) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", cor)
	var n := KitUI.estilo("botao", 10.0)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", KitUI.estilo("botao_hover", 10.0))
	b.add_theme_stylebox_override("pressed", KitUI.estilo("botao_press", 10.0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_hover_color", Color(0.22, 0.12, 0.04))
	b.add_theme_color_override("font_outline_color", Color(0.10, 0.06, 0.02, 0.9))
	b.add_theme_constant_override("outline_size", 3)
	b.pressed.connect(cb)
	return b


# =============================================================== CONSTRUÇÃO
func _construir() -> void:
	var veu := ColorRect.new()
	veu.color = C_VEU
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.position = Vector2.ZERO
	veu.size = Vector2(1152, 648)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veu)

	add_child(PainelDourado.novo(Vector2(246, 116), Vector2(660, 418), "LOJA DO OREN"))
	var painel := PanelContainer.new()
	painel.position = Vector2(246, 116 + PainelDourado.ALT_CABECALHO)
	painel.custom_minimum_size = Vector2(660, 418 - PainelDourado.ALT_CABECALHO)
	painel.add_theme_stylebox_override("panel", PainelDourado.vazio(16))
	add_child(painel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	painel.add_child(col)

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	col.add_child(topo)
	var espaco := Control.new()
	espaco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(espaco)
	_bt_comprar = _bt("  Comprar  ", _trocar.bind("comprar"), 15)
	_bt_vender = _bt("  Vender  ", _trocar.bind("vender"), 15)
	topo.add_child(_bt_comprar)
	topo.add_child(_bt_vender)
	topo.add_child(_bt("  X  ", _fechar, 15))

	var linha := ColorRect.new()
	linha.color = C_BORDA_FINA
	linha.custom_minimum_size = Vector2(0, 1)
	col.add_child(linha)

	var centro := CenterContainer.new()
	centro.custom_minimum_size = Vector2(0, 282)
	col.add_child(centro)
	_grade = GridContainer.new()
	_grade.columns = COLS
	_grade.add_theme_constant_override("h_separation", 10)
	_grade.add_theme_constant_override("v_separation", 6)
	centro.add_child(_grade)
	for i in range(COLS * LINHAS):
		var cx := VBoxContainer.new()
		cx.add_theme_constant_override("separation", 1)
		var s = SlotItem.new()
		s.tipo = "loja"
		s.indice = i
		s.custom_minimum_size = Vector2(TAM, TAM)
		s.clicado.connect(_abrir_detalhe)
		s.duplo_clique.connect(_duplo)
		cx.add_child(s)
		var r := _txt("", 11, C_SUAVE)
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.custom_minimum_size = Vector2(TAM, 0)
		cx.add_child(r)
		_grade.add_child(cx)
		_slots.append(s)
		_rotulos.append(r)

	var rodape := HBoxContainer.new()
	rodape.add_theme_constant_override("separation", 8)
	col.add_child(rodape)
	var ic := TextureRect.new()
	ic.texture = Dados.carregar_textura("itens/moeda.png")
	ic.custom_minimum_size = Vector2(22, 22)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rodape.add_child(ic)
	_moedas = _txt("", 16, C_OURO)
	rodape.add_child(_moedas)
	rodape.add_child(_txt("     clique num item para ver, duplo clique negocia direto", 12, C_SUAVE))


# ================================================================ CONTEÚDO
func abrir() -> void:
	Estado.preparar_loja()
	_aba = "comprar"
	atualizar()
	EfeitosUI.abrir(self)


func _trocar(aba: String) -> void:
	_aba = aba
	_fechar_detalhe()
	atualizar()


func atualizar() -> void:
	_lista = []
	if _aba == "comprar":
		for linha in Dados.LOJA:
			_lista.append({"id": str(linha["id"]), "qtd": Estado.estoque_de(str(linha["id"]))})
	else:
		for slot in Estado.inventario:
			var id: String = str(slot.get("id", ""))
			if id == "" or id == "moeda":
				continue
			_lista.append({"id": id, "qtd": int(slot["qtd"])})

	for i in range(_slots.size()):
		var s = _slots[i]
		var r: Label = _rotulos[i]
		if i >= _lista.size():
			s.definir("", 0)
			s.modulate = Color(1, 1, 1, 1)
			r.text = ""
			continue
		var id2: String = str(_lista[i]["id"])
		var qtd: int = int(_lista[i]["qtd"])
		s.definir(id2, 0)
		if _aba == "comprar":
			var maxq := Estado.estoque_maximo(id2)
			r.text = "%d/%d" % [qtd, maxq]
			# esgotado fica escuro, como uma sombra do item
			if qtd <= 0:
				s.modulate = Color(0.18, 0.18, 0.20, 1.0)
				r.add_theme_color_override("font_color", C_DESTAQUE)
			else:
				s.modulate = Color(1, 1, 1, 1)
				r.add_theme_color_override("font_color", C_SUAVE)
			r.text += "   %d" % Estado.preco_de(id2)
		else:
			s.modulate = Color(1, 1, 1, 1)
			r.text = "x%d   %d" % [qtd, Estado.preco_venda(id2)]
			r.add_theme_color_override("font_color", C_VERDE)

	_moedas.text = str(Estado.moedas)
	_bt_comprar.add_theme_color_override("font_color", C_DESTAQUE if _aba == "comprar" else C_TEXTO)
	_bt_vender.add_theme_color_override("font_color", C_DESTAQUE if _aba == "vender" else C_TEXTO)


# ================================================================ DETALHE
func _duplo(slot) -> void:
	var id: String = str(slot.id_item)
	if id == "":
		return
	_negociar(id)


func _negociar(id: String) -> void:
	var r: Array = Estado.comprar(id) if _aba == "comprar" else Estado.vender(id)
	if not bool(r[0]) and str(r[1]) != "":
		Estado.mensagem.emit(str(r[1]))
	_fechar_detalhe()
	atualizar()


func _fechar_detalhe() -> void:
	if _detalhe != null and is_instance_valid(_detalhe):
		_detalhe.queue_free()
	_detalhe = null
	if _captura != null and is_instance_valid(_captura):
		_captura.queue_free()
	_captura = null


func _clique_fora(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed:
		_fechar_detalhe()


func _abrir_detalhe(slot) -> void:
	_fechar_detalhe()
	var id: String = str(slot.id_item)
	if id == "" or not Dados.ITENS.has(id):
		return
	_item = id
	var d: Dictionary = Dados.ITENS[id]

	_captura = Control.new()
	_captura.set_anchors_preset(Control.PRESET_FULL_RECT)
	_captura.mouse_filter = Control.MOUSE_FILTER_STOP
	_captura.gui_input.connect(_clique_fora)
	add_child(_captura)

	_detalhe = PanelContainer.new()
	_detalhe.add_theme_stylebox_override("panel", _caixa(Color(0.19, 0.20, 0.24, 0.99), 7, C_BORDA, 2))
	_detalhe.position = Vector2(290, 206)
	_detalhe.custom_minimum_size = Vector2(380, 0)
	add_child(_detalhe)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_detalhe.add_child(v)

	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	var ic := TextureRect.new()
	ic.texture = Dados.carregar_textura(str(d["sprite"]))
	ic.custom_minimum_size = Vector2(44, 44)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	topo.add_child(ic)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	tv.add_child(_txt(str(d["nome"]), 17, C_TEXTO))
	if _aba == "comprar":
		var e := Estado.estoque_de(id)
		tv.add_child(_txt("em estoque: %d de %d" % [e, Estado.estoque_maximo(id)], 12, C_SUAVE if e > 0 else C_DESTAQUE))
	else:
		tv.add_child(_txt("você tem: %d" % Estado.contar_item(id), 12, C_SUAVE))
	topo.add_child(tv)
	v.add_child(topo)

	for b in Dados.bonus_de(id):
		v.add_child(_txt("  +%d  %s" % [int(b["valor"]), str(b["nome"])], 13, C_VERDE))
	if d.has("cura"):
		v.add_child(_txt("Recupera %d de vida" % int(d["cura"]), 13, C_VERDE))
	if d.has("mana"):
		v.add_child(_txt("Recupera %d de mana" % int(d["mana"]), 13, Color(0.52, 0.76, 1.0)))
	var lore := Dados.lore_de(id)
	if lore != "":
		var ll := _txt(lore, 12, Color(0.72, 0.74, 0.78))
		ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ll.custom_minimum_size = Vector2(352, 0)
		v.add_child(ll)

	var preco := Estado.preco_de(id) if _aba == "comprar" else Estado.preco_venda(id)
	v.add_child(_txt("%s: %d moedas" % ["Preço" if _aba == "comprar" else "Pagam", preco], 15, C_OURO))

	var bs := HBoxContainer.new()
	bs.add_theme_constant_override("separation", 8)
	v.add_child(bs)
	if _aba == "comprar":
		if Estado.estoque_de(id) > 0:
			bs.add_child(_bt("  Comprar  ", _negociar.bind(id), 15, C_VERDE))
		else:
			bs.add_child(_txt("  esgotado  ", 15, C_DESTAQUE))
	else:
		bs.add_child(_bt("  Vender  ", _negociar.bind(id), 15, C_VERDE))
	bs.add_child(_bt("  Fechar  ", _fechar_detalhe, 15))


func _fechar() -> void:
	_fechar_detalhe()
	EfeitosUI.fechar(self)
	fechado.emit()
