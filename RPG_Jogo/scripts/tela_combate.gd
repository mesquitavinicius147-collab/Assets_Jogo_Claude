extends CanvasLayer
##============================================================================
## TELA DE COMBATE  —  só a APARÊNCIA. A conta toda está em motor_combate.gd.
##============================================================================
## Layout inspirado no Final Fantasy 7: equipe à direita, inimigos acima e
## à esquerda, janelas azuis embaixo. Se um dia o combate virar tempo real
## no mapa, é este arquivo que some — o motor continua igual.
##============================================================================

const MotorCombate = preload("res://scripts/motor_combate.gd")
const NumeroFlutuante = preload("res://scripts/numero_flutuante.gd")
const EfeitoCura = preload("res://scripts/efeito_cura.gd")
const BarraMonstro = preload("res://scripts/barra_monstro.gd")
const EfeitoCombate = preload("res://scripts/efeito_combate.gd")
const TelaVitoria = preload("res://scripts/tela_vitoria.gd")

# Que efeito cada magia toca. Magia nova sem entrada aqui usa "arcano".
const EFEITO_MAGIA := {"faisca": "trovao", "gelo": "gelo", "explosao": "fogo"}

signal terminou(resultado: String)
signal jogador_escolheu()

# ---- paleta no estilo FF7
const AZUL_FUNDO := Color(0.16, 0.10, 0.06, 0.94)
const AZUL_BORDA := Color(0.84, 0.66, 0.28)
const COR_TEXTO := Color(0.96, 0.97, 1.0)
const COR_ROTULO := Color(0.88, 0.80, 0.62)
const COR_MP := Color(0.45, 0.95, 1.0)
const COR_MORTO := Color(1.0, 0.36, 0.36)

const ESCALA_SPRITE := 2.4
const BASE_Y := 458.0

# Linha do CHÃO de cada posto: o sprite sobe a própria altura a partir
# daqui, então monstro grande e monstro pequeno pisam no mesmo chão.
# Tudo fica logo acima das janelas (BASE_Y = 458), sem subir na paisagem.
# O jogador e os monstros dividem a mesma linha reta.
const LINHA_CHAO := 424.0
const CENTRO_INIMIGOS := 352.0
const VAO_INIMIGOS := 130.0
const POS_ALIADOS := [Vector2(822.0, LINHA_CHAO), Vector2(888.0, 392.0), Vector2(952.0, 444.0)]

var motor = null
var _atores: Dictionary = {}       # uid -> {no, sprite, barra, base}
var _acao_escolhida: Dictionary = {}
var _esperando: bool = false
var _fim: bool = false
var _anim: float = 0.0

var _campo: Node2D
var _hud: Control
var _janela_menu: PanelContainer
var _menu: VBoxContainer
var _titulo_menu: Label
var _linhas_nome: Array = []
var _linhas_hp: Array = []
var _linhas_mp: Array = []
var _banner: Label
var _fundo: TextureRect


func _ready() -> void:
	layer = 10
	_construir()


func _process(delta: float) -> void:
	_anim += delta
	# só quem se mexe de verdade (slime, morcego) troca de quadro
	for uid in _atores:
		var a: Dictionary = _atores[uid]
		var sp: Sprite2D = a["sprite"]
		if sp.vframes != Anim4D.LINHAS and sp.hframes > 1:
			sp.frame = int(_anim * 1.8) % sp.hframes


# =========================================================== CONSTRUÇÃO
func _estilo_janela() -> StyleBox:
	# a mesma madeira com ouro dos outros menus
	return KitUI.estilo("painel_escuro", 22.0)


func _rotulo(txt: String, tam: int, cor: Color, negrito: bool = false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4 if negrito else 3)
	return l


func _janela(pos: Vector2, tam: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.size = tam
	p.custom_minimum_size = tam
	p.add_theme_stylebox_override("panel", _estilo_janela())
	_hud.add_child(p)
	return p


func _construir() -> void:
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)

	var fundo := TextureRect.new()
	fundo.name = "Fundo"
	_fundo = fundo
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(fundo)

	var veu := ColorRect.new()
	veu.color = Color(0.02, 0.03, 0.06, 0.28)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(veu)

	_campo = Node2D.new()
	_campo.name = "Campo"
	add_child(_campo)

	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)

	# --- janela de ações (só aparece no seu turno)
	_janela_menu = _janela(Vector2(18, BASE_Y), Vector2(236, 176))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	_janela_menu.add_child(col)
	_titulo_menu = _rotulo("", 12, COR_ROTULO)
	col.add_child(_titulo_menu)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 1)
	col.add_child(_menu)
	_janela_menu.visible = false

	# --- janela de nomes
	var jn := _janela(Vector2(266, BASE_Y), Vector2(268, 176))
	var cn := VBoxContainer.new()
	cn.add_theme_constant_override("separation", 6)
	jn.add_child(cn)
	cn.add_child(_rotulo("NOME", 12, COR_ROTULO, true))

	# --- janela de status
	var js := _janela(Vector2(546, BASE_Y), Vector2(588, 176))
	var cs := VBoxContainer.new()
	cs.add_theme_constant_override("separation", 6)
	js.add_child(cs)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 0)
	cs.add_child(cab)
	var h1 := _rotulo("HP", 12, COR_ROTULO, true)
	h1.custom_minimum_size = Vector2(230, 0)
	cab.add_child(h1)
	var h2 := _rotulo("MP", 12, COR_ROTULO, true)
	h2.custom_minimum_size = Vector2(120, 0)
	cab.add_child(h2)

	# três linhas fixas (jogador + até 2 NPCs)
	_linhas_nome.clear(); _linhas_hp.clear(); _linhas_mp.clear()
	for i in range(3):
		var ln := _rotulo("", 19, COR_TEXTO, true)
		cn.add_child(ln)
		_linhas_nome.append(ln)
		var lin := HBoxContainer.new()
		lin.add_theme_constant_override("separation", 0)
		cs.add_child(lin)
		var lh := _rotulo("", 19, COR_TEXTO, true)
		lh.custom_minimum_size = Vector2(230, 0)
		lin.add_child(lh)
		var lm := _rotulo("", 19, COR_MP, true)
		lm.custom_minimum_size = Vector2(120, 0)
		lin.add_child(lm)
		_linhas_hp.append(lh)
		_linhas_mp.append(lm)

	# --- faixa de resultado
	# regra dos menus: palavra com moldura atrás fica no meio dela
	for janela in [_janela_menu, jn, js]:
		EfeitosUI.centralizar(janela)

	# --- faixa de resultado
	_banner = _rotulo("", 46, Color(1, 0.94, 0.62), true)
	_banner.add_theme_constant_override("outline_size", 8)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.position = Vector2(-340, 112)
	_banner.custom_minimum_size = Vector2(680, 0)
	_banner.size = Vector2(680, 60)
	_banner.visible = false
	_hud.add_child(_banner)


# =============================================================== INÍCIO
func iniciar(ids_monstros: Array, fundo_caminho: String) -> void:
	if _fundo != null:
		_fundo.texture = Dados.carregar_textura(fundo_caminho)

	motor = MotorCombate.new()
	var aliados: Array = [motor.do_jogador()]
	for n in Estado.equipe:
		aliados.append(motor.do_npc(n))
	var inimigos: Array = []
	for id in ids_monstros:
		inimigos.append(motor.do_monstro(id))
	var u := 0
	for c in aliados + inimigos:
		c["_uid"] = "c%d" % u
		u += 1
	motor.iniciar(aliados, inimigos)

	_montar_campo()
	_atualizar_status()
	_laco()


func _montar_campo() -> void:
	for c in _campo.get_children():
		_campo.remove_child(c)
		c.queue_free()
	_atores.clear()

	# Os dois grupos ficam no CHÃO, logo acima das janelas de baixo.
	# Os menus começam em BASE_Y (458), então o pé do sprite mais baixo
	# fica por volta de 436: perto, mas sem grudar.
	var inimigos: Array = motor.inimigos
	for i in range(inimigos.size()):
		var x := CENTRO_INIMIGOS + (float(i) - float(inimigos.size() - 1) * 0.5) * VAO_INIMIGOS
		_criar_ator(inimigos[i], Vector2(x, LINHA_CHAO), true)

	var aliados: Array = motor.aliados
	for i in range(aliados.size()):
		_criar_ator(aliados[i], POS_ALIADOS[mini(i, POS_ALIADOS.size() - 1)], false)


func _criar_ator(c: Dictionary, chao: Vector2, inimigo: bool) -> void:
	var no := Node2D.new()
	_campo.add_child(no)

	var sp := Sprite2D.new()
	var caminho: String = str(c["sprite"])
	var alt_sprite: float
	var base: Vector2
	if Dados.e_4d(caminho):
		# monstros olham para a direita, a equipe para a esquerda
		Anim4D.preparar(sp, caminho)
		sp.frame_coords = Vector2i(0, Anim4D.DIREITA if inimigo else Anim4D.ESQUERDA)
		sp.scale = Vector2(ESCALA_SPRITE, ESCALA_SPRITE)
		no.add_child(sp)
		alt_sprite = _alto(sp)
		# o pé fica 16 unidades abaixo do centro do quadro
		base = Vector2(chao.x, chao.y - 16.0 * ESCALA_SPRITE)
	else:
		sp.texture = Dados.carregar_textura(caminho)
		sp.hframes = Dados.quadros_de(caminho)
		sp.frame = 0
		sp.scale = Vector2(ESCALA_SPRITE, ESCALA_SPRITE)
		sp.flip_h = not inimigo        # equipe olha para a esquerda
		no.add_child(sp)
		# o ponto recebido é o CHÃO; o centro do sprite sobe meia altura.
		alt_sprite = _alto(sp)
		base = Vector2(chao.x, chao.y - alt_sprite)
	no.position = base
	no.z_index = int(chao.y / 8.0)

	var registro := {"no": no, "sprite": sp, "base": base, "barra": null, "fase": randf() * 6.0}
	if inimigo:
		var barra = BarraMonstro.new()
		var chefe := Dados.e_chefe(str(c["chave"]))
		# se já existe uma barra perto na horizontal, sobe esta para não colidir
		var desvio := 0.0
		for outro in _atores.values():
			if outro["barra"] == null:
				continue
			if absf(float(outro["base"].x) - base.x) < 118.0:
				desvio += 20.0
		barra.position = Vector2(0, -alt_sprite - (46.0 if chefe else 24.0) - desvio)
		no.add_child(barra)
		barra.montar(str(c["nome"]), int(c["vida_max"]), chefe)
		registro["barra"] = barra
	_atores[str(c["_uid"])] = registro


## Distância do centro do sprite até o alto da cabeça, já na escala.
func _alto(sp: Sprite2D) -> float:
	return float(sp.texture.get_height()) / float(maxi(1, sp.vframes)) * ESCALA_SPRITE * 0.5


func _ator(c: Dictionary) -> Dictionary:
	return _atores.get(str(c.get("_uid", "")), {})


# ============================================================== STATUS
func _atualizar_status() -> void:
	var aliados: Array = motor.aliados
	for i in range(3):
		var tem := i < aliados.size()
		_linhas_nome[i].text = ""
		_linhas_hp[i].text = ""
		_linhas_mp[i].text = ""
		if not tem:
			continue
		var c: Dictionary = aliados[i]
		var vivo: bool = int(c["vida"]) > 0
		_linhas_nome[i].text = str(c["nome"])
		_linhas_nome[i].add_theme_color_override("font_color", COR_TEXTO if vivo else COR_MORTO)
		_linhas_hp[i].text = "%d/%d" % [int(c["vida"]), int(c["vida_max"])]
		_linhas_hp[i].add_theme_color_override("font_color", COR_TEXTO if vivo else COR_MORTO)
		if bool(c.get("jogador", false)):
			_linhas_mp[i].text = "%d" % Estado.mana
		else:
			_linhas_mp[i].text = "—"
	for c in motor.aliados + motor.inimigos:
		var a := _ator(c)
		if a.is_empty():
			continue
		if a["barra"] != null:
			a["barra"].atualizar(int(c["vida"]))
		if int(c["vida"]) <= 0:
			continue
		a["sprite"].modulate = Color(1, 1, 1, 1)


# =============================================================== TURNOS
func _laco() -> void:
	var seguranca := 0
	while true:
		seguranca += 1
		if seguranca > 2000:
			await _finalizar("fuga")
			return
		_atualizar_status()
		var situacao: String = motor.situacao()
		if situacao != "andamento":
			await _finalizar(situacao)
			return

		var ator = motor.atual()
		if ator == null:
			motor.avancar()
			continue

		var acao: Dictionary = {}
		if bool(ator.get("jogador", false)):
			_esperando = true
			_mostrar_menu(ator)
			await jogador_escolheu
			if _fim:
				return
			acao = _acao_escolhida
		else:
			_esconder_menu()
			await get_tree().create_timer(0.45).timeout
			if _fim:
				return
			acao = motor.ia_escolher(ator)

		_esconder_menu()
		await _executar(ator, acao)
		if _fim:
			return
		motor.avancar()


func _executar(ator: Dictionary, acao: Dictionary) -> void:
	var tipo := str(acao.get("tipo", "atacar"))

	if tipo == "fugir":
		if randf() < 0.55:
			_banner.text = "FUGIU"
			_banner.visible = true
			await get_tree().create_timer(0.8).timeout
			await _finalizar("fuga")
			return
		_mostrar_aviso(ator, "Não deu!")
		await get_tree().create_timer(0.6).timeout
		return

	# avanço do atacante na direção do alvo
	if tipo == "atacar" and acao.has("alvo"):
		await _investida(ator, acao["alvo"])

	var eventos: Array = motor.executar(ator, acao)
	for e in eventos:
		var alvo: Dictionary = e["alvo"]
		match str(e["tipo"]):
			"dano":
				_efeito(alvo, _efeito_da_acao(acao))
				_numero(alvo, "-%d" % int(e["valor"]), Color(1.0, 0.36, 0.33), int(e["valor"]) >= 100)
				_tremer(alvo)
				var ad := _ator(alvo)
				if not ad.is_empty() and ad["barra"] != null:
					ad["barra"].atualizar(int(alvo["vida"]))
			"cura":
				_numero(alvo, "+%d" % int(e["valor"]), Color(0.52, 1.0, 0.56), false)
				_curar_efeito(alvo)
			"aviso":
				_mostrar_aviso(alvo, str(e.get("texto", "")))
			"morte":
				_morrer(alvo)
		await get_tree().create_timer(0.12).timeout

	_atualizar_status()
	await get_tree().create_timer(0.42).timeout


# ============================================================ ANIMAÇÕES
func _investida(ator: Dictionary, alvo: Dictionary) -> void:
	var a := _ator(ator)
	var b := _ator(alvo)
	if a.is_empty() or b.is_empty():
		return
	var no: Node2D = a["no"]
	var base: Vector2 = a["base"]
	var dir: Vector2 = (Vector2(b["base"]) - base).normalized()
	var tw := create_tween()
	tw.tween_property(no, "position", base + dir * 54.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(no, "position", base, 0.16).set_trans(Tween.TRANS_QUAD)
	await tw.finished


## Qual efeito a ação toca: corte para ataque físico, e o da magia usada.
func _efeito_da_acao(acao: Dictionary) -> String:
	if str(acao.get("tipo", "")) == "magia":
		return str(EFEITO_MAGIA.get(str(acao.get("id", "")), "arcano"))
	return "corte"


func _efeito(alvo: Dictionary, qual: String) -> void:
	var a := _ator(alvo)
	if a.is_empty():
		return
	var sp: Sprite2D = a["sprite"]
	var tam: float = _alto(sp) * 1.04
	var e = EfeitoCombate.new()
	e.position = Vector2(a["base"])
	e.z_index = 60
	_campo.add_child(e)
	e.montar(qual, tam)


func _numero(alvo: Dictionary, txt: String, cor: Color, grande: bool) -> void:
	var a := _ator(alvo)
	if a.is_empty():
		return
	var n = NumeroFlutuante.new()
	var sp: Sprite2D = a["sprite"]
	var alto := _alto(sp)
	n.position = Vector2(a["base"]) + Vector2(0, -alto - 14.0)
	_campo.add_child(n)
	n.montar(txt, cor, grande)


func _tremer(alvo: Dictionary) -> void:
	var a := _ator(alvo)
	if a.is_empty():
		return
	var no: Node2D = a["no"]
	var base: Vector2 = a["base"]
	var tw := create_tween()
	for i in range(3):
		tw.tween_property(no, "position", base + Vector2(randf_range(-7, 7), randf_range(-4, 4)), 0.045)
	tw.tween_property(no, "position", base, 0.05)
	var sp: Sprite2D = a["sprite"]
	var tw2 := create_tween()
	tw2.tween_property(sp, "modulate", Color(1.0, 0.55, 0.55), 0.06)
	tw2.tween_property(sp, "modulate", Color(1, 1, 1), 0.16)


func _curar_efeito(alvo: Dictionary) -> void:
	var a := _ator(alvo)
	if a.is_empty():
		return
	var e = EfeitoCura.new()
	e.position = Vector2(a["base"]) + Vector2(0, 16)
	_campo.add_child(e)
	e.montar(34.0)


## Animação de morte: clarão branco, o corpo afunda girando e some.
## Some mesmo — antes ficava um fantasma transparente na tela.
func _morrer(alvo: Dictionary) -> void:
	var a := _ator(alvo)
	if a.is_empty():
		return
	var no: Node2D = a["no"]
	var sp: Sprite2D = a["sprite"]
	if a["barra"] != null:
		var twb := create_tween()
		twb.tween_property(a["barra"], "modulate:a", 0.0, 0.25)
	var tw := create_tween()
	tw.tween_property(sp, "modulate", Color(3.0, 3.0, 3.0, 1.0), 0.09)
	tw.tween_property(sp, "modulate", Color(1.4, 1.1, 1.1, 1.0), 0.07)
	tw.set_parallel(true)
	tw.tween_property(sp, "modulate:a", 0.0, 0.42)
	tw.tween_property(sp, "scale", Vector2(ESCALA_SPRITE * 1.25, ESCALA_SPRITE * 0.18), 0.42).set_trans(Tween.TRANS_BACK)
	tw.tween_property(no, "rotation", randf_range(-0.9, 0.9), 0.42)
	tw.tween_property(no, "position", Vector2(no.position) + Vector2(0, 18.0), 0.42)
	tw.chain().tween_callback(_esconder_no.bind(no))
	_poeira(no.position)


func _esconder_no(no: Node2D) -> void:
	if is_instance_valid(no):
		no.visible = false


func _poeira(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.texture = Dados.carregar_textura("ui/particula.png")
	p.position = pos + Vector2(0, 34)
	p.amount = 20
	p.lifetime = 0.7
	p.one_shot = true
	p.explosiveness = 0.9
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(26, 4)
	p.direction = Vector2(0, -1)
	p.spread = 60.0
	p.gravity = Vector2(0, 160)
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 110.0
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.5
	p.color = Color(0.82, 0.78, 0.70, 0.9)
	_campo.add_child(p)
	p.emitting = true


func _mostrar_aviso(ator: Dictionary, txt: String) -> void:
	if txt == "":
		return
	var a := _ator(ator)
	if a.is_empty():
		return
	var n = NumeroFlutuante.new()
	var sp: Sprite2D = a["sprite"]
	var alto := _alto(sp)
	n.position = Vector2(a["base"]) + Vector2(0, -alto - 30.0)
	_campo.add_child(n)
	n.montar(txt, Color(0.85, 0.92, 1.0), false)


# ================================================================ MENUS
func _esconder_menu() -> void:
	_janela_menu.visible = false


func _mostrar_menu(ator: Dictionary) -> void:
	_janela_menu.visible = true
	_menu_principal(ator)


func _limpar_menu() -> void:
	for b in _menu.get_children():
		_menu.remove_child(b)
		b.queue_free()


func _botao(txt: String, cb: Callable, ativo: bool = true) -> void:
	var b := Button.new()
	b.text = txt
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.disabled = not ativo
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", COR_TEXTO)
	b.add_theme_color_override("font_hover_color", Color(1, 0.95, 0.55))
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.56, 0.68))
	var vazio := StyleBoxEmpty.new()
	b.add_theme_stylebox_override("normal", vazio)
	b.add_theme_stylebox_override("disabled", vazio)
	b.add_theme_stylebox_override("focus", vazio)
	var realce := StyleBoxFlat.new()
	realce.bg_color = Color(0.22, 0.40, 0.85, 0.55)
	realce.set_corner_radius_all(3)
	b.add_theme_stylebox_override("hover", realce)
	b.add_theme_stylebox_override("pressed", realce)
	b.pressed.connect(cb)
	_menu.add_child(b)


func _menu_principal(ator: Dictionary) -> void:
	_limpar_menu()
	_titulo_menu.text = "SUA VEZ"
	_botao("Atacar", _acao_atacar.bind(ator))
	_botao("Magia", _menu_magias.bind(ator), not Estado.magias_disponiveis().is_empty())
	_botao("Item", _menu_itens.bind(ator))
	_botao("Defender", _confirmar.bind({"tipo": "defender"}))
	_botao("Fugir", _confirmar.bind({"tipo": "fugir"}))


func _acao_atacar(ator: Dictionary) -> void:
	_escolher_alvo(ator, {"tipo": "atacar"}, motor.vivos(motor.inimigos))


func _menu_magias(ator: Dictionary) -> void:
	_limpar_menu()
	_titulo_menu.text = "MP  %d/%d" % [Estado.mana, Estado.mana_max()]
	for id in Estado.magias_disponiveis():
		var m: Dictionary = Dados.MAGIAS[id]
		var custo: int = int(m["custo"])
		_botao("%s  %d" % [str(m["nome"]), custo], _usar_magia.bind(ator, str(id)), Estado.mana >= custo)
	_botao("Voltar", _menu_principal.bind(ator))


func _usar_magia(ator: Dictionary, id: String) -> void:
	var m: Dictionary = Dados.MAGIAS[id]
	if not Estado.gastar_mana(int(m["custo"])):
		return
	var alvos_tipo := str(m["alvos"])
	if alvos_tipo == "todos":
		_confirmar({"tipo": "magia", "id": id})
	elif alvos_tipo == "aliado":
		_escolher_alvo(ator, {"tipo": "magia", "id": id}, motor.vivos(motor.aliados))
	else:
		_escolher_alvo(ator, {"tipo": "magia", "id": id}, motor.vivos(motor.inimigos))


func _menu_itens(ator: Dictionary) -> void:
	_limpar_menu()
	_titulo_menu.text = "ITENS"
	var achou := false
	for slot in Estado.inventario:
		var id: String = str(slot.get("id", ""))
		if id == "" or not Dados.ITENS[id].has("cura"):
			continue
		achou = true
		_botao("%s  x%d" % [str(Dados.ITENS[id]["nome"]), int(slot["qtd"])],
			_confirmar.bind({"tipo": "item", "id": id}))
	if not achou:
		_menu.add_child(_rotulo("  nenhum item de cura", 14, Color(0.6, 0.66, 0.78)))
	_botao("Voltar", _menu_principal.bind(ator))


func _escolher_alvo(ator: Dictionary, acao: Dictionary, alvos: Array) -> void:
	# com um alvo só, não faz sentido perguntar
	if alvos.size() == 1:
		var unica := acao.duplicate()
		unica["alvo"] = alvos[0]
		_confirmar(unica)
		return
	_limpar_menu()
	_titulo_menu.text = "ALVO"
	for alvo in alvos:
		var a: Dictionary = alvo
		var escolha := acao.duplicate()
		escolha["alvo"] = a
		_botao("%s  %d" % [str(a["nome"]), int(a["vida"])], _confirmar.bind(escolha))
	_botao("Voltar", _menu_principal.bind(ator))


func _confirmar(acao: Dictionary) -> void:
	if not _esperando:
		return
	_esperando = false
	_acao_escolhida = acao
	_esconder_menu()
	jogador_escolheu.emit()


# ========================================================== FIM DA LUTA
func _finalizar(resultado: String) -> void:
	if _fim:
		return
	_fim = true
	_esconder_menu()
	_atualizar_status()

	for c in motor.aliados:
		if bool(c.get("jogador", false)):
			Estado.vida = maxi(0, int(c["vida"]))
		elif c["ref"] != null:
			c["ref"]["vida"] = maxi(0, int(c["vida"]))

	var xp_bruto := 0
	var ouro_ganho := 0
	var itens_ganhos: Array = []      # [{"id": String, "qtd": int}]
	var derrotados := 0

	if resultado == "vitoria":
		var soma: Dictionary = {}     # id -> quantidade somada
		var ordem: Array = []         # mantém a ordem em que cairam
		derrotados = motor.inimigos.size()
		for c in motor.inimigos:
			xp_bruto += int(c.get("xp", 0))
			var id_m: String = str(c["chave"])
			for entrada in Dados.MONSTROS[id_m].get("loot", []):
				var item: String = str(entrada[0])
				var q := randi_range(int(entrada[1]), int(entrada[2]))
				if q <= 0:
					continue
				Estado.adicionar_item(item, q)
				if item == "moeda":
					ouro_ganho += q
					continue
				if not soma.has(item):
					soma[item] = 0
					ordem.append(item)
				soma[item] = int(soma[item]) + q
		for id_i in ordem:
			itens_ganhos.append({"id": id_i, "qtd": int(soma[id_i])})
		Estado.dar_xp("attack", int(round(xp_bruto * 0.4)))
		Estado.dar_xp("defence", int(round(xp_bruto * 0.3)))
		Estado.dar_xp("hitpoints", int(round(xp_bruto * 0.3)))
		if Estado.nivel("magic") > 1:
			Estado.dar_xp("magic", int(round(xp_bruto * 0.15)))
		Estado.dar_xp_equipe(xp_bruto)
		Estado.monstros_derrotados += motor.inimigos.size()
		for n in Estado.equipe:
			Estado.mudar_lealdade(n, 1)
	elif resultado == "derrota":
		Estado.mortes += 1
		Estado.vida = maxi(1, int(Estado.vida_max() * 0.3))
		for n in Estado.equipe:
			n["vida"] = Estado.vida_max_npc(n)
			Estado.mudar_lealdade(n, -5)
		_banner.text = "DERROTA"
		_banner.add_theme_color_override("font_color", Color(1, 0.46, 0.44))

	if resultado == "derrota":
		_banner.visible = true
		_banner.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_banner, "modulate:a", 1.0, 0.25)

	Estado.vitais_mudaram.emit()

	if resultado == "vitoria":
		# o resumo do saque segura a tela até o jogador apertar ESPAÇO
		await get_tree().create_timer(0.45).timeout
		if not is_inside_tree():
			return
		var tela = TelaVitoria.new()
		add_child(tela)
		tela.montar(xp_bruto, ouro_ganho, itens_ganhos, derrotados)
		await tela.fechou
	else:
		await get_tree().create_timer(1.6).timeout
	terminou.emit(resultado)
	queue_free()


func _exit_tree() -> void:
	_fim = true
	if _esperando:
		_esperando = false
		jogador_escolheu.emit()
