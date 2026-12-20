extends Control
##============================================================================
## TELA DO BAÚ  —  só de retirada.
##============================================================================
## Mostra o que está dentro. Duplo clique tira uma pilha, ESPAÇO tira tudo
## e fecha, ESC sai a qualquer momento. Não dá para guardar nada aqui: baú
## é achado, não armário.
##============================================================================

signal fechou()

const SlotItem = preload("res://scripts/slot_item.gd")
const PainelDourado = preload("res://scripts/painel_dourado.gd")

const COLUNAS := 5
const TAM_SLOT := 62.0
const VAO := 8.0
const LARG := 440.0

var chave: String = ""

var _slots: Array = []
var _grade: GridContainer
var _moldura: Control
var _caixa: PanelContainer
var _rodape: Label
var _pronto: bool = false


func _ready() -> void:
	modulate.a = 0.0
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 80


func abrir(ch: String) -> void:
	chave = ch
	var veu := ColorRect.new()
	veu.color = Color(0.010, 0.020, 0.040, 0.80)
	veu.position = Vector2.ZERO
	veu.size = Vector2(1152, 648)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veu)

	var n: int = (Estado.conteudo_bau(chave) as Array).size()
	var linhas: int = maxi(2, int(ceil(float(n) / float(COLUNAS))))
	var alto_grade: float = float(linhas) * (TAM_SLOT + VAO)
	var altura: float = PainelDourado.ALT_CABECALHO + alto_grade + 64.0
	var pos := Vector2((1152.0 - LARG) * 0.5, (648.0 - altura) * 0.5)

	_moldura = PainelDourado.novo(pos, Vector2(LARG, altura), "BAÚ")
	add_child(_moldura)

	_caixa = PanelContainer.new()
	_caixa.position = pos + Vector2(0.0, PainelDourado.ALT_CABECALHO)
	_caixa.size = Vector2(LARG, altura - PainelDourado.ALT_CABECALHO)
	_caixa.custom_minimum_size = _caixa.size
	_caixa.add_theme_stylebox_override("panel", PainelDourado.vazio(14))
	add_child(_caixa)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_caixa.add_child(col)

	var centro := CenterContainer.new()
	centro.custom_minimum_size = Vector2(0, alto_grade)
	col.add_child(centro)
	_grade = GridContainer.new()
	_grade.columns = COLUNAS
	_grade.add_theme_constant_override("h_separation", int(VAO))
	_grade.add_theme_constant_override("v_separation", int(VAO))
	centro.add_child(_grade)
	for i in range(COLUNAS * linhas):
		var s = SlotItem.new()
		s.tipo = "bau"
		s.indice = i
		s.custom_minimum_size = Vector2(TAM_SLOT, TAM_SLOT)
		s.duplo_clique.connect(_pegar_um)
		_grade.add_child(s)
		_slots.append(s)

	_rodape = Label.new()
	_rodape.add_theme_font_size_override("font_size", 12)
	_rodape.add_theme_color_override("font_color", PainelDourado.ROTULO)
	_rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_rodape)

	_atualizar()
	pivot_offset = get_viewport_rect().size * 0.5
	scale = EfeitosUI.ESCALA_FECHADO
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, EfeitosUI.ABRIR)
	tw.tween_property(self, "scale", Vector2.ONE, EfeitosUI.ABRIR) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished
	_pronto = true


func _atualizar() -> void:
	var lista: Array = Estado.conteudo_bau(chave)
	for i in range(_slots.size()):
		if i < lista.size():
			_slots[i].definir(str(lista[i]["id"]), int(lista[i]["qtd"]))
		else:
			_slots[i].definir("", 0)
	if lista.is_empty():
		_rodape.text = "O baú está vazio.          [ESC] sai"
	else:
		_rodape.text = "duplo clique pega um     [ESPAÇO] pega tudo     [ESC] sai"


func _pegar_um(slot) -> void:
	if not _pronto:
		return
	var id := Estado.retirar_do_bau(chave, int(slot.indice))
	if id == "":
		return
	Estado.mensagem.emit("Pegou %s." % str(Dados.ITENS[id]["nome"]))
	Estado.vitais_mudaram.emit()
	_atualizar()


func _pegar_tudo() -> void:
	var n := Estado.esvaziar_bau(chave)
	if n > 0:
		Estado.mensagem.emit("Esvaziou o baú: %d item(ns)." % n)
		Estado.vitais_mudaram.emit()
	_atualizar()
	if Estado.bau_vazio(chave):
		_sair()


func _unhandled_input(e: InputEvent) -> void:
	if not _pronto:
		return
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if e.keycode == KEY_ESCAPE:
		_sair()
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_SPACE:
		_pegar_tudo()
		get_viewport().set_input_as_handled()


func _sair() -> void:
	if not _pronto:
		return
	_pronto = false
	# some devagar, encolhendo, antes de devolver o controle
	pivot_offset = size * 0.5
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 0.0, EfeitosUI.FECHAR)
	tw.tween_property(self, "scale", EfeitosUI.ESCALA_FECHADO, EfeitosUI.FECHAR)
	await tw.finished
	fechou.emit()
	queue_free()
