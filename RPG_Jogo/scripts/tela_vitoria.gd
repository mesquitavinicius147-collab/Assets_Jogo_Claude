extends Control
##============================================================================
## TELA DE VITÓRIA  —  o resumo do que a luta rendeu.
##============================================================================
## Painel dourado: XP com barra de progresso, ouro, e a lista de itens com
## a cor da raridade. Sai com ESPAÇO; não existe botão de "pegar tudo".
##============================================================================

signal fechou()

const LARG := 648.0
const COLUNAS := 2
const ALT_LINHA := 66.0
const LARG_COLUNA := 300.0

# ---- marcos verticais, medidos a partir do topo do painel
const Y_CAB1 := 86.0       # "RECOMPENSAS"
const Y_CAIXA := 106.0     # caixa de XP e ouro
const ALT_CAIXA := 114.0
const Y_CAB2 := 244.0      # "ITENS OBTIDOS"
const Y_ITENS := 266.0

# ---- paleta dourada
const OURO       := Color(0.84, 0.66, 0.28)
const OURO_CLARO := Color(1.00, 0.88, 0.54)
const OURO_ESC   := Color(0.40, 0.28, 0.09)
const FUNDO      := Color(0.125, 0.082, 0.050, 0.99)
const FUNDO_CX   := Color(0.200, 0.137, 0.086, 1.0)
const TEXTO      := Color(0.98, 0.95, 0.88)
const ROTULO     := Color(0.82, 0.73, 0.57)

var _rect := Rect2()
var _frac: float = 0.0
var _alt_itens: float = 0.0
var _itens: Array = []
var _dica: Label
var _pronto: bool = false
var _t: float = 0.0


func _ready() -> void:
	# invisível desde o primeiro quadro: nada de piscar antes do esmaecer
	modulate.a = 0.0
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 90


## itens: lista de {"id": String, "qtd": int}
func montar(xp: int, ouro: int, itens: Array, derrotados: int) -> void:
	_itens = itens
	var linhas: int = maxi(1, int(ceil(float(itens.size()) / float(COLUNAS))))
	_alt_itens = (ALT_LINHA * float(linhas)) if not itens.is_empty() else 46.0
	var altura: float = Y_ITENS + _alt_itens + 58.0
	_rect = Rect2(Vector2((1152.0 - LARG) * 0.5, (648.0 - altura) * 0.5 - 14.0),
		Vector2(LARG, altura))

	var px := _rect.position.x
	var py := _rect.position.y

	# ---------------------------------------------------------- faixa
	var fx := px + (LARG - 430.0) * 0.5
	var titulo := _rotulo("VITÓRIA!", 38, OURO_CLARO, fx, py - 24.0, 430.0, true, 46.0)
	titulo.add_theme_constant_override("outline_size", 7)
	titulo.add_theme_color_override("font_outline_color", OURO_ESC)
	_rotulo("MONSTRO DERROTADO!" if derrotados <= 1 else "%d MONSTROS DERROTADOS!" % derrotados,
		14, OURO, fx, py + 24.0, 430.0, true, 20.0)

	# ---------------------------------------------------------- cabeçalhos
	_cabecalho("RECOMPENSAS", py + Y_CAB1)
	_cabecalho("ITENS OBTIDOS", py + Y_CAB2)

	# ---------------------------------------------------------- XP
	var ix := px + 44.0
	var iy := py + Y_CAIXA + 16.0
	_icone("ui/ic_xp.png", ix, iy, 42.0)
	_rotulo("EXP GANHA:", 13, ROTULO, ix + 56.0, iy - 2.0, 200.0, false)
	_rotulo("+%s XP" % _milhar(xp), 23, Color(0.74, 0.92, 1.0),
		ix + 56.0, iy + 16.0, 220.0, false, 30.0)

	var nv := Estado.nivel("attack")
	var xp_at := int(Estado.habilidades.get("attack", 0))
	var base := Dados.xp_para_nivel(nv)
	var topo := Dados.xp_para_nivel(mini(99, nv + 1))
	_frac = 0.0 if topo <= base else clampf(float(xp_at - base) / float(topo - base), 0.0, 1.0)
	_rotulo("Ataque  Nv %d" % nv, 11, ROTULO, ix + 56.0, py + Y_CAIXA + 82.0, 120.0, false)
	_rotulo("%d%%" % int(round(_frac * 100.0)), 11, OURO_CLARO,
		ix + 56.0, py + Y_CAIXA + 82.0, 194.0, false).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# ---------------------------------------------------------- ouro
	var ox := px + 416.0
	_icone("ui/ic_ouro.png", ox, iy, 42.0)
	_rotulo("OURO:", 13, ROTULO, ox + 56.0, iy - 2.0, 200.0, false)
	_rotulo("%s G" % _milhar(ouro), 23, OURO_CLARO, ox + 56.0, iy + 16.0, 220.0, false, 30.0)
	_rotulo("Monstros derrotados:  %d" % derrotados, 11, ROTULO,
		px + 324.0, py + Y_CAIXA + 82.0, LARG - 348.0, true)

	# ---------------------------------------------------------- itens
	if itens.is_empty():
		_rotulo("Nenhum item desta vez.", 14, ROTULO, px, py + Y_ITENS + 10.0, LARG, true)
	else:
		for i in range(itens.size()):
			_celula(i, itens[i])

	# ---------------------------------------------------------- rodapé
	_dica = _rotulo("Pressione [ESC] para sair", 15, OURO,
		px, _rect.end.y - 38.0, LARG, true, 24.0)

	# esmaecer lento, como transição de slide: a luta some, o resumo nasce
	modulate.a = 0.0
	visible = true
	queue_redraw()
	var tw := create_tween()
	tw.tween_interval(0.30)
	tw.tween_property(self, "modulate:a", 1.0, 0.95).set_trans(Tween.TRANS_SINE)
	await tw.finished
	_pronto = true


func _celula(i: int, dado: Dictionary) -> void:
	var id: String = str(dado["id"])
	var col: int = i % COLUNAS
	var lin: int = i / COLUNAS
	var cx: float = _rect.position.x + 26.0 + float(col) * LARG_COLUNA
	var cy: float = _rect.position.y + Y_ITENS + float(lin) * ALT_LINHA

	_icone(str(Dados.ITENS[id]["sprite"]), cx + 18.0, cy + 14.0, 32.0)
	_rotulo(str(Dados.ITENS[id]["nome"]), 14, TEXTO, cx + 68.0, cy + 9.0, 212.0, false, 20.0)
	_rotulo(Dados.nome_raridade(id), 11, Dados.cor_raridade(id),
		cx + 68.0, cy + 29.0, 212.0, false, 18.0)

	var q := _rotulo("x%d" % int(dado["qtd"]), 12, OURO_CLARO,
		cx + 26.0, cy + 36.0, 30.0, false, 16.0)
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	q.add_theme_constant_override("outline_size", 5)
	q.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.09))


# ------------------------------------------------------------------ DESENHO
func _draw() -> void:
	draw_rect(Rect2(0, 0, 1152, 648), Color(0.01, 0.02, 0.04, 0.88))
	if _rect.size.x <= 0.0:
		return

	# moldura: dourado escuro / dourado / escuro / miolo
	_quadro(_rect, 0.0, OURO_ESC)
	_quadro(_rect, 3.0, OURO)
	_quadro(_rect, 6.0, OURO_ESC)
	_quadro(_rect, 8.0, FUNDO)
	draw_polyline(_pontos(_rect, 15.0), OURO.lerp(FUNDO, 0.45), 1.0)

	# losangos nos cantos
	for c in [_rect.position + Vector2(16, 16), Vector2(_rect.end.x - 16, _rect.position.y + 16),
			Vector2(_rect.position.x + 16, _rect.end.y - 16), _rect.end - Vector2(16, 16)]:
		_losango(c, 5.0, OURO_CLARO)

	var px := _rect.position.x
	var py := _rect.position.y

	# faixa do título
	var faixa := Rect2(px + (LARG - 430.0) * 0.5, py - 30.0, 430.0, 84.0)
	_quadro(faixa, 0.0, OURO_ESC, 12.0)
	_quadro(faixa, 3.0, OURO, 11.0)
	_quadro(faixa, 6.0, Color(0.075, 0.055, 0.03, 1.0), 10.0)
	# rabichos da fita
	for s in [-1.0, 1.0]:
		var bx: float = faixa.get_center().x + s * (faixa.size.x * 0.5)
		var pts := PackedVector2Array([Vector2(bx, faixa.position.y + 14.0),
			Vector2(bx + s * 26.0, faixa.position.y + 26.0),
			Vector2(bx, faixa.position.y + 58.0)])
		draw_colored_polygon(pts, OURO_ESC)

	# caixa das recompensas
	var cx := Rect2(px + 24.0, py + Y_CAIXA, LARG - 48.0, ALT_CAIXA)
	_quadro(cx, 0.0, OURO.lerp(FUNDO, 0.55), 8.0)
	_quadro(cx, 1.0, FUNDO_CX, 8.0)
	draw_line(Vector2(px + 324.0, cx.position.y + 14.0),
		Vector2(px + 324.0, cx.end.y - 14.0), OURO.lerp(FUNDO, 0.5), 1.0)

	# barra de XP
	var bx := px + 100.0
	var by := py + Y_CAIXA + 64.0
	draw_rect(Rect2(bx - 2.0, by - 2.0, 198.0, 14.0), OURO_ESC)
	draw_rect(Rect2(bx, by, 194.0, 10.0), Color(0.04, 0.05, 0.10))
	var fatias := 26
	for i in range(fatias):
		var f0 := float(i) / float(fatias)
		if f0 >= _frac:
			break
		var w: float = minf(194.0 / float(fatias) + 1.0, 194.0 * (_frac - f0))
		draw_rect(Rect2(bx + 194.0 * f0, by, w, 10.0),
			Color(0.35, 0.90, 1.0).lerp(Color(0.86, 0.45, 1.0), f0))
	if _frac > 0.02:
		draw_rect(Rect2(bx, by, 194.0 * _frac, 3.0), Color(1, 1, 1, 0.33))

	# linhas dos cabeçalhos, com um vão no meio para o texto
	for y in [py + Y_CAB1 + 11.0, py + Y_CAB2 + 11.0]:
		draw_line(Vector2(px + 44.0, y), Vector2(px + 224.0, y), OURO.lerp(FUNDO, 0.4), 1.0)
		draw_line(Vector2(px + LARG - 224.0, y), Vector2(px + LARG - 44.0, y), OURO.lerp(FUNDO, 0.4), 1.0)
		_losango(Vector2(px + 232.0, y), 4.0, OURO)
		_losango(Vector2(px + LARG - 232.0, y), 4.0, OURO)

	# caixa que abriga a lista de itens
	var ci := Rect2(px + 24.0, py + Y_ITENS - 12.0, LARG - 48.0, _alt_itens + 20.0)
	_quadro(ci, 0.0, OURO.lerp(FUNDO, 0.55), 8.0)
	_quadro(ci, 1.0, FUNDO_CX, 8.0)

	draw_line(Vector2(px + 60.0, _rect.end.y - 44.0),
		Vector2(px + LARG - 60.0, _rect.end.y - 44.0), OURO.lerp(FUNDO, 0.55), 1.0)

	# molduras dos itens, na cor da raridade
	for i in range(_itens.size()):
		var col: int = i % COLUNAS
		var lin: int = i / COLUNAS
		var ix := px + 26.0 + float(col) * LARG_COLUNA
		var iy := py + Y_ITENS + float(lin) * ALT_LINHA
		var cor: Color = Dados.cor_raridade(str(_itens[i]["id"]))
		var cai := Rect2(ix + 10.0, iy + 6.0, 48.0, 48.0)
		draw_rect(cai, Color(cor.r, cor.g, cor.b, 0.16))
		draw_rect(cai, cor.lerp(FUNDO, 0.25), false, 2.0)


func _quadro(r: Rect2, inset: float, cor: Color, corte: float = 14.0) -> void:
	draw_colored_polygon(_pontos(r, inset, corte), cor)


func _pontos(r: Rect2, inset: float, corte: float = 14.0) -> PackedVector2Array:
	var a := r.position + Vector2(inset, inset)
	var b := r.end - Vector2(inset, inset)
	var c: float = maxf(2.0, corte - inset)
	return PackedVector2Array([
		Vector2(a.x + c, a.y), Vector2(b.x - c, a.y), Vector2(b.x, a.y + c),
		Vector2(b.x, b.y - c), Vector2(b.x - c, b.y), Vector2(a.x + c, b.y),
		Vector2(a.x, b.y - c), Vector2(a.x, a.y + c), Vector2(a.x + c, a.y)])


func _losango(c: Vector2, r: float, cor: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0),
		c + Vector2(0, r), c + Vector2(-r, 0)]), cor)


# ------------------------------------------------------------------ PEÇAS
func _cabecalho(txt: String, y: float) -> void:
	var l := _rotulo(txt, 15, OURO_CLARO, _rect.position.x, y, LARG, true, 22.0)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.09))


func _icone(caminho: String, x: float, y: float, tam: float) -> void:
	var t := TextureRect.new()
	t.texture = Dados.retrato(caminho)
	t.position = Vector2(x, y)
	t.size = Vector2(tam, tam)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)


func _rotulo(txt: String, tam: int, cor: Color, x: float, y: float, larg: float,
		centro: bool = true, alt: float = 0.0) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.position = Vector2(x, y)
	l.size = Vector2(larg, alt if alt > 0.0 else float(tam) + 8.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centro else HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _milhar(n: int) -> String:
	var s := str(absi(n))
	var saida := ""
	var c := 0
	for i in range(s.length() - 1, -1, -1):
		saida = s[i] + saida
		c += 1
		if c % 3 == 0 and i > 0:
			saida = "." + saida
	return ("-" if n < 0 else "") + saida


# ------------------------------------------------------------------ SAÍDA
func _process(d: float) -> void:
	_t += d
	if _dica != null:
		_dica.modulate.a = 0.55 + 0.45 * (0.5 + 0.5 * sin(_t * 3.4))


func _unhandled_input(e: InputEvent) -> void:
	if not _pronto:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE or e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER:
			_sair()
			get_viewport().set_input_as_handled()


func _sair() -> void:
	if not _pronto:
		return
	_pronto = false
	fechou.emit()
	queue_free()
