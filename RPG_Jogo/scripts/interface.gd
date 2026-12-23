extends CanvasLayer
##============================================================================
## INTERFACE  —  HUD, minimapa, avisos, menus e diálogos.
##============================================================================

const Minimapa = preload("res://scripts/minimapa.gd")
const PainelDourado = preload("res://scripts/painel_dourado.gd")
const BarraStatus = preload("res://scripts/barra_status.gd")
const MarcadorDia = preload("res://scripts/marcador_dia.gd")
const MenuPersonagem = preload("res://scripts/menu_personagem.gd")
const TelaLoja = preload("res://scripts/tela_loja.gd")

signal recrutar_pedido(id_npc: String)
signal dialogo_fechado()
signal pedido_salvar()
signal pedido_carregar()

const C_PAINEL := Color(0.125, 0.082, 0.050, 0.97)
const C_SUB := Color(0.200, 0.137, 0.086)
const C_BORDA := Color(0.84, 0.66, 0.28)
const C_TEXTO := Color(0.98, 0.95, 0.88)
const C_SUAVE := Color(0.82, 0.73, 0.57)
const C_OK := Color(0.55, 0.85, 0.58)
const C_FALTA := Color(0.92, 0.57, 0.52)
const C_OURO := Color(1.00, 0.88, 0.54)

var _b_vida: Control
var _b_mana: Control
var _b_stam: Control
var _avisos: VBoxContainer
var _botao_e: Panel
var _barra_acao: ProgressBar
var _painel: PanelContainer
var _painel_conteudo: VBoxContainer
var _painel_titulo: Label
var _dialogo: PanelContainer
var _dialogo_corpo: VBoxContainer
var _ultima_fala: Dictionary = {}
var _veu: ColorRect
var _veu_texto: Label

var minimapa: Control
var mapa_completo: PanelContainer
var _mapa_grande: Control
var personagem: Control
var loja: Control
var loja_aberta: bool = false
var bau_aberto: bool = false

var painel_aberto: bool = false
var dialogo_aberto: bool = false
var mapa_aberto: bool = false
var _aba := "equipe"
var _pulso := 0.0
var _hud: Array = []


func _ready() -> void:
	EfeitosUI.ligar_cliques(get_tree())
	layer = 5
	_construir()
	Estado.vitais_mudaram.connect(_atualizar_vitais)
	Estado.stamina_mudou.connect(_atualizar_vitais)
	Estado.inventario_mudou.connect(_ao_mudar_itens)
	Estado.equipe_mudou.connect(_ao_mudar_itens)
	Estado.equipamento_mudou.connect(_ao_mudar_itens)
	Estado.mensagem.connect(mostrar_aviso)
	_atualizar_vitais()


func _process(delta: float) -> void:
	if _botao_e.visible:
		_pulso += delta * 3.4
		var e := 1.0 + sin(_pulso) * 0.045
		_botao_e.scale = Vector2(e, e)


# ------------------------------------------------------------- utilitários
## Veste um PanelContainer com a moldura da casa e devolve a coluna onde o
## conteúdo entra. A moldura é filha, então acompanha o tamanho sozinha.
func _dourar(p: PanelContainer, titulo: String = "", lado: int = 28) -> VBoxContainer:
	p.add_theme_stylebox_override("panel", PainelDourado.vazio(0))
	p.add_child(PainelDourado.novo(Vector2.ZERO, Vector2.ZERO, titulo))
	var m := MarginContainer.new()
	var topo := int(PainelDourado.ALT_CABECALHO) if titulo != "" else 16
	m.add_theme_constant_override("margin_top", topo)
	m.add_theme_constant_override("margin_left", lado)
	m.add_theme_constant_override("margin_right", lado)
	m.add_theme_constant_override("margin_bottom", lado if titulo != "" else 20)
	p.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	return v


func _caixa(cor: Color, raio: int = 5, borda: Color = C_BORDA, lb: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.set_content_margin_all(11)
	if lb > 0:
		s.set_border_width_all(lb)
		s.border_color = borda
	return s


func _txt(t: String, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("outline_size", 3)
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


# =============================================================== CONSTRUÇÃO
func _construir() -> void:
	# ---------- barras, sem fundo nenhum
	var barras := VBoxContainer.new()
	barras.position = Vector2(16, 14)
	barras.add_theme_constant_override("separation", 3)
	add_child(barras)
	_b_vida = BarraStatus.new(); _b_vida.montar("ui/ic_vida.png", Color(0.80, 0.20, 0.24), Color(1.0, 0.46, 0.46))
	_b_mana = BarraStatus.new(); _b_mana.montar("ui/ic_mana.png", Color(0.22, 0.44, 0.86), Color(0.52, 0.74, 1.0))
	_b_stam = BarraStatus.new(); _b_stam.montar("ui/ic_stamina.png", Color(0.86, 0.70, 0.18), Color(1.0, 0.90, 0.46))
	for b in [_b_vida, _b_mana, _b_stam]:
		barras.add_child(b)
	_hud.append(barras)

	# ---------- marcador de período no topo, centralizado
	var marcador := MarcadorDia.new()
	marcador.set_anchors_preset(Control.PRESET_CENTER_TOP)
	marcador.position = Vector2(-230, 6)
	marcador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(marcador)
	_hud.append(marcador)

	# ---------- minimapa, dentro de uma moldura dourada que ele não ultrapassa
	var m_frente := PainelDourado.novo(Vector2.ZERO, Vector2(258, 198))
	m_frente.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	m_frente.position = Vector2(-272, 12)
	m_frente.size = Vector2(258, 198)
	add_child(m_frente)
	_hud.append(m_frente)

	minimapa = Minimapa.new()
	minimapa.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	minimapa.position = Vector2(-258, 26)
	minimapa.custom_minimum_size = Vector2(230, 170)
	minimapa.size = Vector2(230, 170)
	minimapa.escala = 5.0
	minimapa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimapa)
	_hud.append(minimapa)

	# ---------- avisos: canto inferior esquerdo, subindo
	_avisos = VBoxContainer.new()
	_avisos.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_avisos.position = Vector2(16, -246)
	_avisos.custom_minimum_size = Vector2(300, 200)
	_avisos.alignment = BoxContainer.ALIGNMENT_END
	_avisos.add_theme_constant_override("separation", 5)
	_avisos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_avisos)
	_hud.append(_avisos)

	# ---------- botão E
	var rodape := VBoxContainer.new()
	rodape.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	rodape.position = Vector2(-150, -92)
	rodape.custom_minimum_size = Vector2(300, 0)
	rodape.alignment = BoxContainer.ALIGNMENT_CENTER
	rodape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rodape)
	_hud.append(rodape)
	var centro := CenterContainer.new()
	centro.custom_minimum_size = Vector2(300, 52)
	rodape.add_child(centro)
	_botao_e = Panel.new()
	_botao_e.custom_minimum_size = Vector2(46, 46)
	_botao_e.pivot_offset = Vector2(23, 23)
	_botao_e.add_theme_stylebox_override("panel", KitUI.estilo("slot_mini", 4.0))
	centro.add_child(_botao_e)
	var le := _txt("E", 22, Color(0.30, 0.18, 0.06))
	le.add_theme_color_override("font_outline_color", Color(1.0, 0.95, 0.80, 0.55))
	le.add_theme_constant_override("outline_size", 4)
	le.set_anchors_preset(Control.PRESET_FULL_RECT)
	le.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	le.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_botao_e.add_child(le)
	_botao_e.visible = false

	_barra_acao = ProgressBar.new()
	_barra_acao.show_percentage = false
	_barra_acao.max_value = 1.0
	_barra_acao.custom_minimum_size = Vector2(300, 9)
	_barra_acao.visible = false
	rodape.add_child(_barra_acao)

	# ---------- menu Personagem
	personagem = MenuPersonagem.new()
	personagem.visible = false
	personagem.fechado.connect(fechar_painel)
	add_child(personagem)

	# ---------- loja
	loja = TelaLoja.new()
	loja.visible = false
	loja.fechado.connect(_fechou_loja)
	add_child(loja)

	# ---------- barra de menus no canto inferior direito
	var barra_menus := PanelContainer.new()
	# mesma folga da beirada que o minimapa tem lá em cima
	barra_menus.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	barra_menus.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	barra_menus.grow_vertical = Control.GROW_DIRECTION_BEGIN
	barra_menus.offset_left = -14.0
	barra_menus.offset_right = -14.0
	barra_menus.offset_top = -14.0
	barra_menus.offset_bottom = -14.0
	add_child(barra_menus)
	_hud.append(barra_menus)
	var cx_barra := _dourar(barra_menus, "", 18)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 6)
	cx_barra.add_child(fila)
	for item in [["ui/menu_personagem.png", "Personagem (I)", _abrir_personagem],
			["ui/menu_equipe.png", "Equipe (O)", _abrir_equipe],
			["ui/menu_mapa.png", "Mapa (M)", alternar_mapa],
			["ui/menu_salvar.png", "Salvar (F5)", _pedir_salvar],
			["ui/menu_carregar.png", "Carregar (F9)", _pedir_carregar]]:
		fila.add_child(_botao_menu(str(item[0]), str(item[1]), item[2]))

	# ---------- painel simples (equipe)
	_painel = PanelContainer.new()
	_painel.set_anchors_preset(Control.PRESET_CENTER)
	_painel.position = Vector2(-290, -250)
	_painel.custom_minimum_size = Vector2(580, 500)
	_painel.visible = false
	add_child(_painel)
	var pcol := _dourar(_painel, "EQUIPE")
	_painel_titulo = _txt("", 14, C_SUAVE); pcol.add_child(_painel_titulo)
	_painel_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rol := ScrollContainer.new()
	rol.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rol.custom_minimum_size = Vector2(0, 418)
	pcol.add_child(rol)
	_painel_conteudo = VBoxContainer.new()
	_painel_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_painel_conteudo.add_theme_constant_override("separation", 7)
	rol.add_child(_painel_conteudo)

	# ---------- mapa completo
	mapa_completo = PanelContainer.new()
	mapa_completo.set_anchors_preset(Control.PRESET_CENTER)
	mapa_completo.position = Vector2(-470, -290)
	mapa_completo.custom_minimum_size = Vector2(940, 580)
	mapa_completo.visible = false
	add_child(mapa_completo)
	var mc := _dourar(mapa_completo, "MAPA")
	var dica := _txt("arraste para olhar em volta     M ou Esc fecha", 12, C_SUAVE)
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mc.add_child(dica)
	_mapa_grande = Minimapa.new()
	_mapa_grande.custom_minimum_size = Vector2(884, 486)
	_mapa_grande.size = Vector2(884, 486)
	_mapa_grande.completo = true
	_mapa_grande.mouse_filter = Control.MOUSE_FILTER_STOP
	mc.add_child(_mapa_grande)

	# ---------- diálogo
	_dialogo = PanelContainer.new()
	_dialogo.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_dialogo.position = Vector2(-300, -250)
	_dialogo.custom_minimum_size = Vector2(600, 0)
	_dialogo.visible = false
	add_child(_dialogo)
	_dialogo_corpo = _dourar(_dialogo)
	_dialogo_corpo.add_theme_constant_override("separation", 7)

	# ---------- véu de transição
	_veu = ColorRect.new()
	_veu.color = Color(0, 0, 0, 0)
	_veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veu.visible = false
	add_child(_veu)
	_veu_texto = _txt("", 26, Color(0.95, 0.95, 0.92))
	_veu_texto.set_anchors_preset(Control.PRESET_CENTER)
	_veu_texto.position = Vector2(-220, -16)
	_veu_texto.custom_minimum_size = Vector2(440, 32)
	_veu_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_veu_texto.modulate.a = 0.0
	add_child(_veu_texto)


## Botão de ícone da barra de menus, no estilo das caixas cinza.
func _botao_menu(icone: String, dica: String, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(46, 46)
	b.tooltip_text = dica
	b.icon = Dados.carregar_textura(icone)
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 28)
	b.add_theme_stylebox_override("normal", KitUI.estilo("slot_mini", 8.0))
	b.add_theme_stylebox_override("hover", KitUI.estilo("slot_sel", 8.0))
	b.add_theme_stylebox_override("pressed", KitUI.estilo("slot_sel", 8.0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(cb)
	return b


func _abrir_personagem() -> void:
	alternar_painel("personagem")


func _abrir_equipe() -> void:
	alternar_painel("equipe")


func _pedir_salvar() -> void:
	pedido_salvar.emit()


func _pedir_carregar() -> void:
	pedido_carregar.emit()


# ------------------------------------------------------------------- LOJA
func abrir_loja() -> void:
	fechar_painel()
	fechar_mapa()
	loja_aberta = true
	loja.abrir()
	_revisar_hud()


func _fechou_loja() -> void:
	loja_aberta = false
	_revisar_hud()


func fechar_loja() -> void:
	if loja_aberta:
		loja._fechar()


# ================================================================= HUD
func _atualizar_vitais() -> void:
	_b_vida.definir(float(Estado.vida), float(Estado.vida_max()))
	_b_mana.definir(float(Estado.mana), float(Estado.mana_max()))
	_b_stam.definir(Estado.stamina, Estado.STAMINA_MAX)


func _ao_mudar_itens() -> void:
	_atualizar_vitais()
	if painel_aberto:
		if _aba == "personagem":
			personagem.atualizar()
		else:
			_redesenhar_painel()


## Aviso que nasce de baixo, sobe, fica um pouco e some aos poucos.
func mostrar_aviso(txt: String) -> void:
	if txt.strip_edges() == "":
		return
	var p := PanelContainer.new()
	var st := KitUI.estilo("painel_escuro", 14.0)
	st.texture_margin_left = 14; st.texture_margin_right = 14
	st.texture_margin_top = 14; st.texture_margin_bottom = 14
	st.modulate_color = Color(1, 1, 1, 0.94)
	p.add_theme_stylebox_override("panel", st)
	p.modulate.a = 0.0
	var l := _txt(txt, 13, C_TEXTO)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(268, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	_avisos.add_child(p)
	while _avisos.get_child_count() > 5:
		var v := _avisos.get_child(0)
		_avisos.remove_child(v)
		v.queue_free()

	# sobe 18px enquanto aparece
	p.position.y += 18.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "modulate:a", 1.0, 0.28)
	tw.tween_property(p, "position:y", p.position.y - 18.0, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(3.2).timeout
	if not is_instance_valid(p):
		return
	var tw2 := create_tween()
	tw2.set_parallel(true)
	tw2.tween_property(p, "modulate:a", 0.0, 0.7)
	tw2.tween_property(p, "position:y", p.position.y - 14.0, 0.7)
	await tw2.finished
	if is_instance_valid(p):
		p.queue_free()


func mostrar_interacao(ligado: bool) -> void:
	if _botao_e.visible == ligado:
		return
	_botao_e.visible = ligado
	if ligado:
		_pulso = 0.0
		_botao_e.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_botao_e, "modulate:a", 1.0, 0.14)


func mostrar_progresso(valor: float) -> void:
	_barra_acao.visible = valor >= 0.0
	_barra_acao.value = maxf(valor, 0.0)


## Escurece e PARA no preto. Quem chamou troca o cenário aqui, com a tela
## já apagada; sem isso dava para ver o mapa antigo um instante antes do salto.
func escurecer(texto: String, dur: float = 0.55) -> void:
	_veu.visible = true
	_veu_texto.text = texto
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(_veu, "color:a", 1.0, dur)
	tw.tween_property(_veu_texto, "modulate:a", 1.0, dur)
	await tw.finished


func clarear(dur: float = 0.7) -> void:
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(_veu_texto, "modulate:a", 0.0, dur * 0.5)
	tw.chain().tween_property(_veu, "color:a", 0.0, dur)
	await tw.finished
	_veu.visible = false


func transicao_dormir(texto: String) -> void:
	await escurecer(texto, 0.9)
	await get_tree().create_timer(0.8).timeout
	await clarear(1.1)


# ============================================================== MINIMAPA
func preparar_minimapa(mapa) -> void:
	minimapa.gerar(mapa)
	_mapa_grande.gerar(mapa)


func atualizar_minimapa(tile: Vector2i, marcas: Array) -> void:
	minimapa.pos_jogador = tile
	minimapa.marcas = marcas
	minimapa.queue_redraw()
	_mapa_grande.pos_jogador = tile
	_mapa_grande.marcas = marcas
	if mapa_aberto:
		_mapa_grande.queue_redraw()


func alternar_mapa() -> void:
	mapa_aberto = not mapa_aberto
	if mapa_aberto:
		EfeitosUI.abrir(mapa_completo)
	else:
		EfeitosUI.fechar(mapa_completo)
	if mapa_aberto:
		fechar_painel()
		_mapa_grande.deslocamento = Vector2.ZERO
		_mapa_grande.queue_redraw()
	_revisar_hud()


func fechar_mapa() -> void:
	mapa_aberto = false
	EfeitosUI.fechar(mapa_completo)
	_revisar_hud()


# =============================================================== PAINÉIS
## Com um painel grande aberto, o HUD sai da frente.
func _mostrar_hud(ligado: bool) -> void:
	for n in _hud:
		if is_instance_valid(n):
			n.visible = ligado


func definir_bau(aberto: bool) -> void:
	bau_aberto = aberto
	_revisar_hud()


func _revisar_hud() -> void:
	_mostrar_hud(not (painel_aberto or mapa_aberto or loja_aberta or bau_aberto))


func alternar_painel(aba: String) -> void:
	if painel_aberto and _aba == aba:
		fechar_painel()
		return
	fechar_mapa()
	_aba = aba
	painel_aberto = true
	if aba == "personagem":
		EfeitosUI.fechar(_painel)
		EfeitosUI.abrir(personagem)
		personagem.atualizar()
	else:
		personagem.limpar_popups()
		EfeitosUI.fechar(personagem)
		EfeitosUI.abrir(_painel)
		_redesenhar_painel()
	_revisar_hud()


func fechar_painel() -> void:
	painel_aberto = false
	EfeitosUI.fechar(_painel)
	personagem.limpar_popups()
	EfeitosUI.fechar(personagem)
	_revisar_hud()


func _redesenhar_painel() -> void:
	for c in _painel_conteudo.get_children():
		_painel_conteudo.remove_child(c)
		c.queue_free()
	if _aba == "equipe":
		_painel_equipe()


func _painel_equipe() -> void:
	_painel_titulo.text = "EQUIPE     %d de %d quartos ocupados" % [Estado.equipe.size(), Estado.quartos_total]
	if Estado.equipe.is_empty():
		_painel_conteudo.add_child(_txt("Você ainda não contratou ninguém.\nProcure pessoas pelo mapa e aperte E para conversar.", 14, C_SUAVE))
		EfeitosUI.centralizar(_painel_conteudo)
		return
	for n in Estado.equipe:
		var d: Dictionary = Dados.NPCS[n["id"]]
		var s: Dictionary = Estado.status_npc(n)
		var caixa := PanelContainer.new()
		caixa.add_theme_stylebox_override("panel", _caixa(C_SUB, 6))
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 12)
		caixa.add_child(linha)

		# retrato
		var moldura := PanelContainer.new()
		moldura.add_theme_stylebox_override("panel", _caixa(Color(0.14, 0.15, 0.18), 4, C_BORDA, 2))
		var retrato := TextureRect.new()
		retrato.texture = Dados.retrato(str(d["sprite"]))
		retrato.custom_minimum_size = Vector2(62, 62)
		retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		moldura.add_child(retrato)
		linha.add_child(moldura)

		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(col)

		var topo := HBoxContainer.new()
		topo.add_theme_constant_override("separation", 8)
		topo.add_child(_txt(str(d["nome"]), 17, C_TEXTO))
		topo.add_child(_txt("rank %s" % str(n["rank"]), 16, C_OURO))
		col.add_child(topo)
		col.add_child(_txt(str(d["titulo"]), 12, C_SUAVE))

		var bv = BarraStatus.new()
		bv.suavizar = false
		bv.larg_trilho = 230.0; bv.alt_trilho = 12.0; bv.segmentos = 10
		bv.montar("ui/ic_vida.png", Color(0.80, 0.20, 0.24), Color(1.0, 0.46, 0.46))
		bv.definir(float(n.get("vida", s["hp"])), float(s["hp"]))
		col.add_child(bv)

		var bl = BarraStatus.new()
		bl.suavizar = false
		bl.larg_trilho = 230.0; bl.alt_trilho = 10.0; bl.segmentos = 10
		bl.montar("", Color(0.36, 0.70, 0.44), Color(0.60, 0.92, 0.66))
		bl.definir(float(n.get("lealdade", 50)), 100.0)
		col.add_child(bl)

		var st := HBoxContainer.new()
		st.add_theme_constant_override("separation", 14)
		for par in [["ATQ", int(s["atq"])], ["DEF", int(s["def"])], ["MAG", int(s["mag"])], ["VEL", int(s["vel"])]]:
			var cx := VBoxContainer.new()
			cx.add_theme_constant_override("separation", 0)
			var a := _txt(str(par[0]), 10, C_SUAVE); a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			a.custom_minimum_size = Vector2(46, 0); cx.add_child(a)
			var b := _txt(str(par[1]), 15, C_TEXTO); b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.custom_minimum_size = Vector2(46, 0); cx.add_child(b)
			st.add_child(cx)
		var prox: int = Dados.RANK_XP[n["rank"]]
		st.add_child(_txt("rank máximo" if prox < 0 else "próx. rank %d/%d" % [int(n["xp_rank"]), prox], 11, C_SUAVE))
		col.add_child(st)

		var n_fixo: Dictionary = n
		col.add_child(_bt("Linha: %s" % ("frente" if str(n["linha"]) == "frente" else "trás"),
			_trocar_linha.bind(n_fixo), 12))
		EfeitosUI.centralizar(col)
		for c in col.get_children():
			if c is BarraStatus or c is Button:
				(c as Control).size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_painel_conteudo.add_child(caixa)


func _trocar_linha(n: Dictionary) -> void:
	n["linha"] = "tras" if str(n["linha"]) == "frente" else "frente"
	Estado.equipe_mudou.emit()


# =============================================================== DIÁLOGO
func fala(arquetipo: String, situacao: String) -> String:
	var banco: Dictionary = Dados.FALAS.get(arquetipo, {})
	var lista: Array = banco.get(situacao, [])
	if lista.is_empty():
		return "..."
	if lista.size() == 1:
		return str(lista[0])
	var chave := "%s/%s" % [arquetipo, situacao]
	var anterior: String = str(_ultima_fala.get(chave, ""))
	var opcoes: Array = []
	for f in lista:
		if str(f) != anterior:
			opcoes.append(str(f))
	var escolhida: String = str(opcoes[randi() % opcoes.size()])
	_ultima_fala[chave] = escolhida
	return escolhida


func abrir_dialogo_npc(npc) -> void:
	dialogo_aberto = true
	EfeitosUI.abrir(_dialogo)
	for c in _dialogo_corpo.get_children():
		_dialogo_corpo.remove_child(c)
		c.queue_free()
	var d: Dictionary = npc.dados()
	var arq: String = str(d["arquetipo"])
	var cond: Dictionary = npc.checar_condicoes()
	var ja: bool = Estado.esta_na_equipe(npc.id_npc)

	var topo := HBoxContainer.new(); topo.add_theme_constant_override("separation", 10)
	# retrato grande, com a expressão da situação
	var expr := "feliz" if ja else ("neutro" if bool(cond["pode"]) else "bravo")
	var quadro := PanelContainer.new()
	quadro.add_theme_stylebox_override("panel", KitUI.estilo("slot", 5.0))
	var img := TextureRect.new()
	img.texture = Dados.retrato_npc(str(d["sprite"]), expr)
	img.custom_minimum_size = Vector2(96, 96)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	quadro.add_child(img)
	_retrato_dialogo = img
	_retrato_sprite = str(d["sprite"])
	topo.add_child(quadro)
	var nome_l := _txt("%s, %s" % [str(d["nome"]), str(d["titulo"])], 17, C_TEXTO)
	nome_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	topo.add_child(nome_l)
	_dialogo_corpo.add_child(topo)

	var lf := _txt("\"%s\"" % fala(arq, "vitoria" if ja else "saudacao"), 15, Color(0.88, 0.88, 0.82))
	lf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lf.custom_minimum_size = Vector2(536, 0)
	_dialogo_corpo.add_child(lf)

	if ja:
		_dialogo_corpo.add_child(_txt("(já está na sua equipe)", 12, C_SUAVE))
	else:
		var c: Dictionary = d.get("condicoes", {})
		_dialogo_corpo.add_child(_txt("Para ele entrar na sua equipe:", 13, Color(0.86, 0.78, 0.62)))
		if bool(c.get("moradia", false)):
			var ok := Estado.tem_quarto_livre()
			_dialogo_corpo.add_child(_txt("  %s um quarto livre  (%d de %d ocupados)" %
				["[ok]" if ok else "[falta]", Estado.equipe.size(), Estado.quartos_total], 13, C_OK if ok else C_FALTA))
		var custo := int(c.get("moedas", 0))
		if custo > 0:
			var okc := Estado.moedas >= custo
			_dialogo_corpo.add_child(_txt("  %s %d moedas  (você tem %d)" %
				["[ok]" if okc else "[falta]", custo, Estado.moedas], 13, C_OK if okc else C_FALTA))
		for skill in c.get("nivel", {}).keys():
			var exig := int(c["nivel"][skill])
			var okn := Estado.nivel(skill) >= exig
			_dialogo_corpo.add_child(_txt("  %s %s nível %d  (você tem %d)" %
				["[ok]" if okn else "[falta]", str(Dados.HABILIDADES[skill]["nome"]), exig, Estado.nivel(skill)],
				13, C_OK if okn else C_FALTA))
		if not bool(cond["pode"]):
			_dialogo_corpo.add_child(_txt("\"%s\"" % fala(arq, str(cond["motivo"])), 14, Color(0.86, 0.72, 0.66)))

	var botoes := HBoxContainer.new(); botoes.add_theme_constant_override("separation", 8)
	_dialogo_corpo.add_child(botoes)
	if not ja and bool(cond["pode"]):
		botoes.add_child(_bt("Contratar (%d moedas)" % npc.custo(),
			_confirmar_recrutamento.bind(str(npc.id_npc), arq), 14))
	botoes.add_child(_bt("Sair da conversa", fechar_dialogo, 14))
	EfeitosUI.centralizar(_dialogo_corpo)
	# a caixa cresce para CIMA a partir da beira da tela, nunca sai dela
	await get_tree().process_frame
	_dialogo.reset_size()
	var alt_tela := get_viewport().get_visible_rect().size.y
	_dialogo.position.y = alt_tela - _dialogo.size.y - 12.0
	_dialogo.pivot_offset = _dialogo.size * 0.5


## Uma fala simples, com um botão que faz alguma coisa e outro para sair.
func abrir_fala(nome: String, texto: String, botao: String, acao: Callable) -> void:
	dialogo_aberto = true
	EfeitosUI.abrir(_dialogo)
	for c in _dialogo_corpo.get_children():
		_dialogo_corpo.remove_child(c)
		c.queue_free()
	_dialogo_corpo.add_child(_txt(nome, 17, C_TEXTO))
	var lf := _txt(texto, 15, Color(0.88, 0.88, 0.82))
	lf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lf.custom_minimum_size = Vector2(536, 0)
	_dialogo_corpo.add_child(lf)
	var botoes := HBoxContainer.new(); botoes.add_theme_constant_override("separation", 8)
	_dialogo_corpo.add_child(botoes)
	botoes.add_child(_bt(botao, func():
		fechar_dialogo()
		acao.call(), 14))
	botoes.add_child(_bt("Recuar", fechar_dialogo, 14))
	EfeitosUI.centralizar(_dialogo_corpo)
	await get_tree().process_frame
	_dialogo.reset_size()
	var alt_tela := get_viewport().get_visible_rect().size.y
	_dialogo.position.y = alt_tela - _dialogo.size.y - 12.0
	_dialogo.pivot_offset = _dialogo.size * 0.5


var _retrato_dialogo: TextureRect = null
var _retrato_sprite: String = ""


func _confirmar_recrutamento(id_npc: String, arquetipo: String) -> void:
	if _retrato_dialogo != null and is_instance_valid(_retrato_dialogo):
		_retrato_dialogo.texture = Dados.retrato_npc(_retrato_sprite, "feliz")
	_dialogo_corpo.add_child(_txt("\"%s\"" % fala(arquetipo, "aceita"), 14, C_OK))
	recrutar_pedido.emit(id_npc)
	fechar_dialogo()


func fechar_dialogo() -> void:
	if not dialogo_aberto:
		return
	dialogo_aberto = false
	EfeitosUI.fechar(_dialogo)
	dialogo_fechado.emit()
