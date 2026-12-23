extends Control
##============================================================================
## MENU PERSONAGEM  —  habilidades, equipamento e inventário num painel só.
##============================================================================
## Esquerda: habilidades com barras e contador.
## Centro:   8 slots de equipamento em volta do personagem, com arrastar.
## Direita:  inventário em grade, separado por abas, com janela de detalhe.
## Tudo em cinza claro e cinza escuro; só os ícones e o seletor têm cor.
##============================================================================

const SlotItem = preload("res://scripts/slot_item.gd")
const PainelDourado = preload("res://scripts/painel_dourado.gd")
const BarraStatus = preload("res://scripts/barra_status.gd")

signal fechado()

const C_PAINEL := Color(0.125, 0.082, 0.050, 0.99)
const C_SUB := Color(0.200, 0.137, 0.086)
const C_BORDA := Color(0.84, 0.66, 0.28)
const C_BORDA_FINA := Color(0.42, 0.34, 0.16)
const C_TEXTO := Color(0.98, 0.95, 0.88)
const C_SUAVE := Color(0.82, 0.73, 0.57)
const C_DESTAQUE := Color(1.00, 0.88, 0.54)
const C_OURO := Color(1.00, 0.88, 0.54)

const COLS_INV := 6
const LINHAS_INV := 7
const TAM_SLOT := 54

var _aba: String = "tudo"
var _col_hab: VBoxContainer
var _grade: GridContainer
var _abas: HBoxContainer
var _slots_equip: Dictionary = {}
var _slots_inv: Array = []
var _bonecos: Sprite2D
var _resumo: VBoxContainer
var _moedas: Label
var _detalhe: PanelContainer
var _confirma: PanelContainer
var _anim: float = 0.0
var _item_detalhe: String = ""
var _captura: Control = null
var _centro: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_construir()
	set_process(true)


func _process(delta: float) -> void:
	if _bonecos != null and visible:
		_anim += delta * 4.0
		# o boneco gira devagar, mostrando as quatro direções
		var dirs := [Vector2.DOWN, Vector2.LEFT, Vector2.UP, Vector2.RIGHT]
		var d: Vector2 = dirs[int(_anim / 8.0) % 4]
		Anim4D.aplicar(_bonecos, d, _anim, 1)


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


func _bt(t: String, cb: Callable, tam: int = 13, cor: Color = C_TEXTO) -> Button:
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


func _coluna(pai: Node, titulo: String, pos: Vector2, tam: Vector2) -> VBoxContainer:
	# a moldura dourada vai atrás; o conteúdo entra numa caixa transparente
	pai.add_child(PainelDourado.novo(pos, tam, titulo))
	var alto: float = PainelDourado.ALT_CABECALHO
	var p := PanelContainer.new()
	p.position = pos + Vector2(0.0, alto)
	p.size = Vector2(tam.x, tam.y - alto)
	p.custom_minimum_size = p.size
	p.add_theme_stylebox_override("panel", PainelDourado.vazio(16))
	pai.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	p.add_child(v)
	return v


# =============================================================== CONSTRUÇÃO
func _construir() -> void:
	_centro = EfeitosUI.area_central(self)
	_centro.add_child(PainelDourado.novo(Vector2(8, 4), Vector2(1136, 640)))

	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_centro.add_child(raiz)

	var titulo := _txt("PERSONAGEM", 20, C_TEXTO)
	titulo.position = Vector2(30, 14)
	raiz.add_child(titulo)
	var dica := _txt("arraste os itens para os slots     I ou Esc fecha", 12, C_SUAVE)
	dica.position = Vector2(190, 20)
	raiz.add_child(dica)
	var fechar := _bt("  X  ", _fechar, 14)
	fechar.position = Vector2(1086, 12)
	raiz.add_child(fechar)

	# ---------------- esquerda: habilidades
	_col_hab = _coluna(raiz, "HABILIDADES", Vector2(22, 46), Vector2(300, 576))

	# ---------------- centro: equipamento
	var centro := _coluna(raiz, "EQUIPAMENTO", Vector2(334, 46), Vector2(372, 576))
	var area := Control.new()
	area.custom_minimum_size = Vector2(352, 392)
	centro.add_child(area)

	var esq: Array = Dados.SLOTS_ESQUERDA
	var dir: Array = Dados.SLOTS_DIREITA
	for i in range(esq.size()):
		_criar_slot_equip(area, str(esq[i]), Vector2(6, 16 + i * 92))
	for i in range(dir.size()):
		_criar_slot_equip(area, str(dir[i]), Vector2(282, 16 + i * 92))

	_bonecos = Sprite2D.new()
	Anim4D.preparar(_bonecos, "personagens/jogador.png")
	_bonecos.scale = Vector2(3.4, 3.4)
	_bonecos.position = Vector2(176, 178)
	area.add_child(_bonecos)

	var linha2 := ColorRect.new()
	linha2.color = C_BORDA_FINA
	linha2.custom_minimum_size = Vector2(0, 1)
	centro.add_child(linha2)
	_resumo = VBoxContainer.new()
	_resumo.add_theme_constant_override("separation", 2)
	centro.add_child(_resumo)

	# ---------------- direita: inventário
	var inv := _coluna(raiz, "INVENTÁRIO", Vector2(718, 46), Vector2(412, 576))
	_abas = HBoxContainer.new()
	_abas.add_theme_constant_override("separation", 4)
	inv.add_child(_abas)
	for cat in Dados.CATEGORIAS:
		var c := str(cat)
		_abas.add_child(_bt(str(Dados.NOMES_CATEGORIA[c]), _trocar_aba.bind(c), 12))

	var centro_grade := CenterContainer.new()
	centro_grade.custom_minimum_size = Vector2(0, 400)
	inv.add_child(centro_grade)
	_grade = GridContainer.new()
	_grade.columns = COLS_INV
	_grade.add_theme_constant_override("h_separation", 5)
	_grade.add_theme_constant_override("v_separation", 5)
	centro_grade.add_child(_grade)
	for i in range(COLS_INV * LINHAS_INV):
		var s = SlotItem.new()
		s.tipo = "inventario"
		s.indice = i
		s.custom_minimum_size = Vector2(TAM_SLOT, TAM_SLOT)
		s.clicado.connect(_abrir_detalhe)
		s.duplo_clique.connect(_duplo_inventario)
		s.soltou.connect(_soltou_em_inventario)
		_grade.add_child(s)
		_slots_inv.append(s)

	var rodape := HBoxContainer.new()
	rodape.add_theme_constant_override("separation", 8)
	inv.add_child(rodape)
	var ic := TextureRect.new()
	ic.texture = Dados.carregar_textura("itens/moeda.png")
	ic.custom_minimum_size = Vector2(22, 22)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rodape.add_child(ic)
	_moedas = _txt("", 16, C_OURO)
	rodape.add_child(_moedas)


func _criar_slot_equip(pai: Node, slot: String, pos: Vector2) -> void:
	var cx := VBoxContainer.new()
	cx.position = pos
	cx.add_theme_constant_override("separation", 2)
	pai.add_child(cx)
	var s = SlotItem.new()
	s.tipo = "equipamento"
	s.slot_equip = slot
	s.custom_minimum_size = Vector2(64, 64)
	s.clicado.connect(_abrir_detalhe)
	s.duplo_clique.connect(_duplo_equipamento)
	s.soltou.connect(_soltou_em_equip)
	cx.add_child(s)
	var l := _txt(str(Dados.NOMES_SLOT[slot]), 10, C_SUAVE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(64, 0)
	cx.add_child(l)
	_slots_equip[slot] = s


# ================================================================ CONTEÚDO
func atualizar() -> void:
	_atualizar_habilidades()
	_atualizar_equipamento()
	_atualizar_inventario()


func _atualizar_habilidades() -> void:
	for c in _col_hab.get_children():
		if c.has_meta("linha"):
			_col_hab.remove_child(c)
			c.queue_free()
	for id in Dados.HABILIDADES:
		var nv := Estado.nivel(id)
		var xp := int(Estado.habilidades[id])
		var base := Dados.xp_para_nivel(nv)
		var topo := Dados.xp_para_nivel(mini(99, nv + 1))
		var atual := xp - base
		var falta := maxi(1, topo - base)

		var cx := VBoxContainer.new()
		cx.set_meta("linha", true)
		cx.add_theme_constant_override("separation", 1)
		var topo_linha := HBoxContainer.new()
		var nome := _txt(str(Dados.HABILIDADES[id]["nome"]), 13, C_TEXTO)
		nome.custom_minimum_size = Vector2(150, 0)
		topo_linha.add_child(nome)
		topo_linha.add_child(_txt("nv %d" % nv, 13, C_OURO))
		cx.add_child(topo_linha)

		var b = BarraStatus.new()
		b.suavizar = false
		b.larg_trilho = 182.0
		b.alt_trilho = 11.0
		b.segmentos = 10
		var cor := Color(0.86, 0.33, 0.33) if bool(Dados.HABILIDADES[id]["combate"]) else Color(0.42, 0.72, 0.52)
		var clara := Color(1.0, 0.56, 0.52) if bool(Dados.HABILIDADES[id]["combate"]) else Color(0.62, 0.92, 0.70)
		b.montar("", cor, clara)
		b.definir(float(atual), float(falta))
		cx.add_child(b)
		_col_hab.add_child(cx)


func _atualizar_equipamento() -> void:
	for slot in Dados.SLOTS:
		var id: String = str(Estado.equipado.get(slot, ""))
		_slots_equip[slot].definir(id, 1)
	for c in _resumo.get_children():
		_resumo.remove_child(c)
		c.queue_free()
	var pares := [["Vida", "%d" % Estado.vida_max()], ["Ataque", "%d" % int(Estado.atq())],
		["Defesa", "%d" % int(Estado.defesa())], ["Magia", "%d" % int(Estado.mag())]]
	var grade := GridContainer.new()
	grade.columns = 4
	grade.add_theme_constant_override("h_separation", 10)
	_resumo.add_child(grade)
	for par in pares:
		var cx := VBoxContainer.new()
		cx.add_theme_constant_override("separation", 0)
		var t := _txt(str(par[0]), 11, C_SUAVE)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.custom_minimum_size = Vector2(78, 0)
		cx.add_child(t)
		var v := _txt(str(par[1]), 16, C_TEXTO)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.custom_minimum_size = Vector2(78, 0)
		cx.add_child(v)
		grade.add_child(cx)


func _atualizar_inventario() -> void:
	var lista: Array = []
	for slot in Estado.inventario:
		var id: String = str(slot.get("id", ""))
		if id == "":
			continue
		if _aba != "tudo" and Dados.categoria_de(id) != _aba:
			continue
		lista.append({"id": id, "qtd": int(slot["qtd"])})
	for i in range(_slots_inv.size()):
		if i < lista.size():
			_slots_inv[i].definir(str(lista[i]["id"]), int(lista[i]["qtd"]))
		else:
			_slots_inv[i].definir("", 0)
	_moedas.text = str(Estado.moedas)
	for i in range(_abas.get_child_count()):
		var b: Button = _abas.get_child(i)
		b.add_theme_color_override("font_color", C_DESTAQUE if str(Dados.CATEGORIAS[i]) == _aba else C_TEXTO)


func _trocar_aba(cat: String) -> void:
	_aba = cat
	_atualizar_inventario()


# ============================================================ ARRASTAR
func _soltou_em_equip(dados, slot) -> void:
	var id: String = str(dados.get("id", ""))
	var origem: String = str(dados.get("origem", ""))
	if origem == "equipamento":
		var de: String = str(dados.get("slot", ""))
		if de != slot.slot_equip:
			Estado.desequipar(de)
			Estado.equipar(id, slot.slot_equip)
	else:
		Estado.equipar(id, slot.slot_equip)
	atualizar()


func _soltou_em_inventario(dados, _slot) -> void:
	if str(dados.get("origem", "")) == "equipamento":
		Estado.desequipar(str(dados.get("slot", "")))
		atualizar()


# ============================================================== DETALHE
func _fechar_detalhe() -> void:
	if _detalhe != null and is_instance_valid(_detalhe):
		_detalhe.queue_free()
	_detalhe = null
	if _captura != null and is_instance_valid(_captura):
		_captura.queue_free()
	_captura = null


## Chamado quando o menu fecha: nenhuma janelinha fica guardada para a
## próxima vez que você abrir.
func limpar_popups() -> void:
	_fechar_confirmacao()
	_fechar_detalhe()


## Duplo clique na mochila: equipa o que é equipável, usa o que é consumível.
func _duplo_inventario(slot) -> void:
	var id: String = str(slot.id_item)
	if id == "" or not Dados.ITENS.has(id):
		return
	var d: Dictionary = Dados.ITENS[id]
	_fechar_detalhe()
	if d.has("equipa"):
		Estado.equipar(id)
	elif d.has("cura") or d.has("mana"):
		Estado.usar_item(id)
	atualizar()


## Duplo clique numa peça equipada: tira ela.
func _duplo_equipamento(slot) -> void:
	if str(slot.id_item) == "":
		return
	_fechar_detalhe()
	Estado.desequipar(str(slot.slot_equip))
	atualizar()


func _abrir_detalhe(slot) -> void:
	_fechar_detalhe()
	var id: String = str(slot.id_item)
	if id == "" or not Dados.ITENS.has(id):
		return
	_item_detalhe = id
	var d: Dictionary = Dados.ITENS[id]

	# camada invisível atrás da janela: clicar fora dela fecha
	_captura = Control.new()
	_captura.set_anchors_preset(Control.PRESET_FULL_RECT)
	_captura.mouse_filter = Control.MOUSE_FILTER_STOP
	_captura.gui_input.connect(_clique_fora)
	add_child(_captura)

	_detalhe = PanelContainer.new()
	_detalhe.add_theme_stylebox_override("panel", _caixa(Color(0.19, 0.20, 0.24, 0.99), 7, C_BORDA, 2))
	_detalhe.position = Vector2(386, 176)
	_detalhe.custom_minimum_size = Vector2(380, 0)
	_centro.add_child(_detalhe)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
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
	var qtd := Estado.contar_item(id)
	tv.add_child(_txt("quantidade: %d" % qtd, 12, C_SUAVE))
	topo.add_child(tv)
	v.add_child(topo)

	var sep := ColorRect.new()
	sep.color = C_BORDA_FINA
	sep.custom_minimum_size = Vector2(0, 1)
	v.add_child(sep)

	if d.has("equipa"):
		v.add_child(_txt("Equipa em: %s" % str(Dados.NOMES_SLOT.get(str(Dados.EQUIPAMENTOS[id]["slot"]) if Dados.EQUIPAMENTOS.has(id) else "", str(d["equipa"]))), 12, C_SUAVE))
		for b in Dados.bonus_de(id):
			v.add_child(_txt("  +%d  %s" % [int(b["valor"]), str(b["nome"])], 13, Color(0.55, 0.85, 0.58)))
	if d.has("cura"):
		v.add_child(_txt("Recupera %d de vida" % int(d["cura"]), 13, Color(0.55, 0.85, 0.58)))
	if d.has("mana"):
		v.add_child(_txt("Recupera %d de mana" % int(d["mana"]), 13, Color(0.52, 0.76, 1.0)))
	if d.has("desc"):
		var ld := _txt(str(d["desc"]), 12, C_SUAVE)
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ld.custom_minimum_size = Vector2(352, 0)
		v.add_child(ld)
	var lore := Dados.lore_de(id)
	if lore != "":
		var sep2 := ColorRect.new()
		sep2.color = C_BORDA_FINA
		sep2.custom_minimum_size = Vector2(0, 1)
		v.add_child(sep2)
		var ll := _txt(lore, 12, Color(0.72, 0.74, 0.78))
		ll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ll.custom_minimum_size = Vector2(352, 0)
		v.add_child(ll)
	if not bool(d.get("chave", false)):
		v.add_child(_txt("Valor de venda: %d moedas" % int(d.get("valor", 0)), 12, C_SUAVE))

	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 8)
	v.add_child(botoes)
	if d.has("cura") or d.has("mana"):
		botoes.add_child(_bt("  Usar  ", _usar_detalhe, 14))
	if d.has("equipa") and str(slot.tipo) == "inventario":
		botoes.add_child(_bt("  Equipar  ", _equipar_detalhe, 14))
	if bool(d.get("chave", false)):
		botoes.add_child(_bt("  Soltar  ", _soltar_detalhe, 14))
	else:
		botoes.add_child(_bt("  Lixeira  ", _pedir_confirmacao, 14, Color(1, 0.62, 0.58)))
	botoes.add_child(_bt("  Fechar  ", _fechar_detalhe, 14))


func _clique_fora(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed:
		_fechar_confirmacao()
		_fechar_detalhe()


func _usar_detalhe() -> void:
	Estado.usar_item(_item_detalhe)
	_fechar_detalhe()
	atualizar()


func _soltar_detalhe() -> void:
	if Estado.remover_item(_item_detalhe, 1):
		Estado.item_solto.emit(_item_detalhe)
	_fechar_detalhe()
	atualizar()


func _equipar_detalhe() -> void:
	Estado.equipar(_item_detalhe)
	_fechar_detalhe()
	atualizar()


func _pedir_confirmacao() -> void:
	if _confirma != null and is_instance_valid(_confirma):
		_confirma.queue_free()
	_confirma = PanelContainer.new()
	_confirma.add_theme_stylebox_override("panel", _caixa(Color(0.22, 0.17, 0.18, 0.99), 7, C_DESTAQUE, 2))
	_confirma.position = Vector2(404, 408)
	_confirma.custom_minimum_size = Vector2(320, 0)
	_centro.add_child(_confirma)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_confirma.add_child(v)
	var l := _txt("Tem certeza que quer apagar esse(s) item(s)?", 14, C_TEXTO)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(292, 0)
	v.add_child(l)
	v.add_child(_txt("Isso não tem volta.", 12, Color(1, 0.66, 0.62)))
	var bs := HBoxContainer.new()
	bs.add_theme_constant_override("separation", 10)
	bs.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(bs)
	bs.add_child(_bt("   SIM   ", _apagar_confirmado, 15, Color(1, 0.62, 0.58)))
	bs.add_child(_bt("   NÃO   ", _fechar_confirmacao, 15))


func _fechar_confirmacao() -> void:
	if _confirma != null and is_instance_valid(_confirma):
		_confirma.queue_free()
	_confirma = null


func _apagar_confirmado() -> void:
	var id := _item_detalhe
	var total := Estado.contar_item(id)
	var onde := Vector2(576, 300)
	if _detalhe != null and is_instance_valid(_detalhe):
		onde = _detalhe.position + Vector2(60, 40)
	if total > 0:
		Estado.remover_item(id, total)
		Estado.mensagem.emit("Você jogou fora: %s." % str(Dados.ITENS[id]["nome"]))
	_fechar_confirmacao()
	_fechar_detalhe()
	atualizar()
	if total > 0:
		_animar_destruicao(id, onde)


## O item balança, estoura e vira pó.
func _animar_destruicao(id: String, onde: Vector2) -> void:
	var ic := TextureRect.new()
	ic.texture = Dados.carregar_textura(str(Dados.ITENS[id]["sprite"]))
	ic.custom_minimum_size = Vector2(52, 52)
	ic.size = Vector2(52, 52)
	ic.pivot_offset = Vector2(26, 26)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.position = onde
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_centro.add_child(ic)

	var tw := create_tween()
	for i in range(4):
		tw.tween_property(ic, "position:x", onde.x + (5.0 if i % 2 == 0 else -5.0), 0.045)
	tw.tween_property(ic, "position:x", onde.x, 0.04)
	tw.set_parallel(true)
	tw.tween_property(ic, "modulate", Color(2.4, 1.3, 1.3, 1.0), 0.10)
	tw.chain().set_parallel(true)
	tw.tween_property(ic, "scale", Vector2(1.9, 0.12), 0.22).set_trans(Tween.TRANS_BACK)
	tw.tween_property(ic, "modulate:a", 0.0, 0.22)
	tw.tween_property(ic, "rotation", randf_range(-0.7, 0.7), 0.22)

	var p := CPUParticles2D.new()
	p.texture = Dados.carregar_textura("ui/particula.png")
	p.position = onde + Vector2(26, 26)
	p.amount = 22
	p.lifetime = 0.55
	p.one_shot = true
	p.explosiveness = 1.0
	p.spread = 180.0
	p.gravity = Vector2(0, 320)
	p.initial_velocity_min = 70.0
	p.initial_velocity_max = 190.0
	p.scale_amount_min = 0.18
	p.scale_amount_max = 0.42
	p.color = Color(0.92, 0.86, 0.72, 0.95)
	_centro.add_child(p)
	p.emitting = true

	await get_tree().create_timer(0.75).timeout
	if is_instance_valid(ic):
		ic.queue_free()
	if is_instance_valid(p):
		p.queue_free()


func _fechar() -> void:
	_fechar_confirmacao()
	_fechar_detalhe()
	fechado.emit()
