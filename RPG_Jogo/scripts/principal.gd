extends Node2D
##============================================================================
## PRINCIPAL  —  monta o mundo e liga as peças.
##============================================================================
## Nenhuma regra de jogo mora aqui, só a montagem: mapa, jogador, monstros,
## NPCs, interface, ciclo de dia e noite e a troca entre superfície e esgoto.
##============================================================================

const MapaMundo = preload("res://scripts/mapa.gd")
const LuzFogo = preload("res://scripts/luz_fogo.gd")
## Em que mapa o jogo começa. Se existir res://mapas/<tema>/<nome>.tscn, o jogo
## usa o mapa DESENHADO; se não existir, cai no mapa de texto antigo.
const MAPA_INICIAL := "Vila1"
const TelaBau = preload("res://scripts/tela_bau.gd")
const CenaRecurso = preload("res://scripts/recurso.gd")
const CenaNpc = preload("res://scripts/npc_mundo.gd")
const CenaJogador = preload("res://scripts/jogador.gd")
const CenaMonstro = preload("res://scripts/monstro_mundo.gd")
const CenaInterface = preload("res://scripts/interface.gd")
const CenaCombate = preload("res://scripts/tela_combate.gd")

const AVISO_TRANCADA := "A porta está trancada com uma magia de escudo poderosa."
const AVISO_ABERTA := "A porta está destrancada e a magia foi desfeita."
const RESPAWN_MONSTRO := 25.0
const DENSIDADE_MONSTROS := 0.45     # fração dos pontos do mapa que nasce
const RAIO_GRUPO := 86.0             # monstros encostados entram na mesma luta
const ALCANCE_DRAGAO := 80.0         # a que distância dá para falar com ele
const MAX_POR_BATALHA := 4
const ALCANCE_INTERACAO := 48.0

var mapa = null
var jogador = null
var camera: Camera2D
var ui = null
var combate = null
var tinta: CanvasModulate

var monstros: Array = []
var decoracoes: Array = []
var recursos: Array = []
var npcs: Array = []
var baus: Array = []
var bau_aberto_tela = null      # TelaBau na tela, se houver
var camas: Array = []
var balcoes: Array = []
var estatuas: Array = []     # estátua do dragão (abre a porta do chefe)
var soltos: Array = []       # itens largados no chão

var em_combate: bool = false
var coletando = null
var trocando_mapa: bool = false
## De onde entrei: [mapa, bloco livre em frente à porta]. É uma pilha, para
## porta dentro de porta (vila -> caverna -> sala do chefe) voltar certo.
var _voltas: Array = []
var _porta_travada: bool = false
var _tempo_coleta: float = 0.0
var _total_coleta: float = 1.0
var _alvo_atual = null
var _tipo_alvo: String = ""
var _mortos: Array = []
var _periodo_atual: String = ""


func _ready() -> void:
	randomize()
	_registrar_inputs()

	ui = CenaInterface.new()
	ui.name = "Interface"
	add_child(ui)
	ui.recrutar_pedido.connect(_on_recrutar)
	ui.dialogo_fechado.connect(_fim_do_dialogo)
	ui.pedido_salvar.connect(_salvar_jogo)
	ui.pedido_carregar.connect(_carregar_jogo)

	tinta = CanvasModulate.new()
	add_child(tinta)

	mapa = MapaMundo.new()
	mapa.name = "Mapa"
	add_child(mapa)

	jogador = CenaJogador.new()
	jogador.name = "Jogador"
	jogador.collision_layer = 2
	jogador.collision_mask = 1
	jogador.add_child(_sprite_de("personagens/jogador.png"))
	jogador.add_child(_colisor(Vector2(18, 12), Vector2(0, 9)))
	jogador.z_index = 5
	add_child(jogador)

	camera = Camera2D.new()
	camera.zoom = Vector2(2.0, 2.0)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	# a câmera também amortece a rotação do zoom em telas diferentes
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	jogador.add_child(camera)
	camera.make_current()

	Relogio.periodo_mudou.connect(_on_periodo_mudou)
	Estado.item_solto.connect(_soltar_no_chao)
	_periodo_atual = Relogio.periodo()
	_carregar_mapa(MAPA_INICIAL, true)
	Estado.mensagem.emit("Bem-vindo! WASD anda, Shift corre, E interage, I abre o personagem.")


# ------------------------------------------------------------------ ENTRADA
func _registrar_inputs() -> void:
	var teclas := {
		"mover_esquerda": [KEY_A, KEY_LEFT], "mover_direita": [KEY_D, KEY_RIGHT],
		"mover_cima": [KEY_W, KEY_UP], "mover_baixo": [KEY_S, KEY_DOWN],
		"correr": [KEY_SHIFT], "interagir": [KEY_E, KEY_SPACE],
		"painel_personagem": [KEY_I], "painel_equipe": [KEY_O],
		"abrir_mapa": [KEY_M],
		"jogo_salvar": [KEY_F5], "jogo_carregar": [KEY_F9], "cancelar": [KEY_ESCAPE],
	}
	for acao in teclas:
		if not InputMap.has_action(acao):
			InputMap.add_action(acao)
		InputMap.action_erase_events(acao)
		for tecla in teclas[acao]:
			var ev := InputEventKey.new()
			ev.physical_keycode = tecla
			InputMap.action_add_event(acao, ev)


# ------------------------------------------------------------------- MUNDO
func _sprite_de(caminho: String, desloc: Vector2 = Vector2.ZERO) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = "Sprite2D"
	if Dados.e_4d(caminho):
		Anim4D.preparar(s, caminho)
	else:
		s.texture = Dados.carregar_textura(caminho)
		s.hframes = Dados.quadros_de(caminho)
		s.frame = 0
	s.position = desloc
	return s


## Ponte ou cais: chão por baixo, mureta da frente por cima e colisão nas laterais.
func _montar_ponte(nome: String, pos: Vector2) -> void:
	var dados: Dictionary = MapaMundo.PONTES[nome]
	for camada in ["fundo", "frente"]:
		var no := Node2D.new()
		var figura := _sprite_de("mapa/%s_%s.png" % [nome, camada])
		figura.hframes = 1      # imagem comprida não é folha de animação
		no.add_child(figura)
		no.global_position = pos
		no.z_index = 1 if camada == "fundo" else 4 + int((pos.y + float(dados["frente"])) / 16.0)
		if camada == "fundo":
			var corpo := StaticBody2D.new()
			corpo.collision_layer = 1
			corpo.collision_mask = 0
			for r: Rect2 in dados["muretas"]:
				corpo.add_child(_colisor(r.size, r.get_center()))
			no.add_child(corpo)
		add_child(no)
		decoracoes.append(no)


## Corpo sólido próprio, para o que precisa sumir junto com o sprite.
func _corpo_solido(nome: String = "Corpo") -> StaticBody2D:
	var sb := StaticBody2D.new()
	sb.name = nome
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := _colisor(Vector2(Dados.TAM_TILE, Dados.TAM_TILE), Vector2.ZERO)
	cs.name = "Forma"
	sb.add_child(cs)
	return sb


func _colisor(tam: Vector2, desloc: Vector2) -> CollisionShape2D:
	var forma := RectangleShape2D.new()
	forma.size = tam
	var cs := CollisionShape2D.new()
	cs.shape = forma
	cs.position = desloc
	return cs


func _limpar_entidades() -> void:
	for lista in [monstros, recursos, npcs, baus, camas, balcoes, decoracoes, estatuas, soltos]:
		for n in lista:
			if is_instance_valid(n):
				n.queue_free()
		lista.clear()
	_mortos.clear()


## Os mapas ficam em pastas por tema; o nome de cada um não se repete.
const PASTAS_MAPA := ["vilas", "cidades", "masmorras", "cavernas", "interiores"]


func _caminho_mapa(nome: String) -> String:
	for pasta in PASTAS_MAPA:
		var cena := "res://mapas/%s/%s.tscn" % [pasta, nome]
		if ResourceLoader.exists(cena):
			return cena
	return "res://mapas/%s.tscn" % nome


func _carregar_mapa(nome: String, primeira: bool = false) -> void:
	_limpar_entidades()
	# mapa desenhado tem prioridade; o de texto é o que ainda não foi convertido
	var cena := _caminho_mapa(nome)
	if ResourceLoader.exists(cena):
		mapa.carregar_cena(cena)
	else:
		mapa.carregar(nome)
	LuzFogo.sempre_escuro = mapa.caverna
	jogador.global_position = mapa.spawn_jogador

	var tam: Vector2 = mapa.tamanho_px()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(tam.x)
	camera.limit_bottom = int(tam.y)
	if primeira:
		camera.reset_smoothing()

	for r in mapa.pontos_recurso:
		var no = CenaRecurso.new()
		if mapa.caverna:        # rochas no tom da caverna
			no.sufixo = "_cav"
		no.add_child(_sprite_de(str(MapaMundo.LEGENDA[r["letra"]]["sprite"])))
		no.add_child(_corpo_solido())
		no.configurar(str(r["letra"]), r["tile"], r["pos"], str(r.get("especie", "")))
		add_child(no)
		no.lembrar("%s:%d,%d" % [mapa.nome_mapa, r["tile"].x, r["tile"].y])
		recursos.append(no)

	if mapa.externo or mapa.caverna:
		for n in mapa.pontos_npc:
			var no2 = CenaNpc.new()
			no2.add_child(_sprite_de(str(Dados.NPCS[str(n["id"])]["sprite"])))
			no2.configurar(str(n["id"]), n["pos"])
			# NPC também é obstáculo: não dá para atravessar
			var corpo := StaticBody2D.new()
			corpo.collision_layer = 1
			corpo.collision_mask = 0
			corpo.add_child(_colisor(Vector2(20, 14), Vector2(0, 9)))
			no2.add_child(corpo)
			add_child(no2)
			npcs.append(no2)

	for info in mapa.pontos_bau:
		var pos: Vector2 = info["pos"]
		var b = Node2D.new()
		var modelo := str(info.get("modelo", ""))
		modelo = modelo if modelo != "" else "bau"
		b.add_child(_sprite_de("mapa/%s.png" % modelo))
		b.set_meta("modelo", modelo)
		b.set_meta("conteudo", info.get("conteudo", PackedStringArray()))
		b.add_child(_corpo_solido())
		b.global_position = pos
		b.z_index = 4 + int(pos.y / 16.0)
		var chave := Estado.chave_bau(mapa.nome_mapa, mapa.tile_em(pos))
		b.set_meta("chave", chave)
		b.set_meta("teste", bool(info.get("teste", false)))
		b.set_meta("simples", bool(info.get("simples", false)))
		add_child(b)
		baus.append(b)
		_atualizar_sprite_bau(b)

	for pos in mapa.pontos_cama:
		var c = Node2D.new()
		c.add_child(_sprite_de("mapa/cama.png"))
		c.add_child(_corpo_solido())
		c.global_position = pos
		c.z_index = 4 + int(pos.y / 16.0)
		add_child(c)
		camas.append(c)

	# móveis altos e fachadas: nós próprios, ordenados pela altura na tela
	for o in mapa.objetos_altos:
		var ponte := str(o["sprite"]).get_file().get_basename()
		if MapaMundo.PONTES.has(ponte):
			_montar_ponte(ponte, o["pos"])
			continue
		var dn := Node2D.new()
		var peca := _sprite_de(str(o["sprite"]))
		if mapa.caverna:
			peca.hframes = 1
		dn.add_child(peca)
		LuzFogo.acender(dn, str(o["sprite"]))
		dn.global_position = o["pos"]
		dn.z_index = 4 + int(Vector2(o["pos"]).y / 16.0)
		add_child(dn)
		if str(o["sprite"]).get_file().begins_with("estatua_dragao"):
			estatuas.append(dn)
			_atualizar_estatua(dn)
		else:
			decoracoes.append(dn)
	for f in mapa.fachadas:
		var r: Rect2 = f["rect"]
		var tex := Dados.carregar_textura(str(f["sprite"]))
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.centered = false
		# a casa cobre o bloco inteiro; a porta da imagem fica na porta do mapa
		var esc: float = float(f["largura_tiles"]) * Dados.TAM_TILE / float(tex.get_width())
		if float(f["largura_tiles"]) <= 0.0:
			esc = 1.0       # entradas: já vêm no tamanho certo (porta = personagem)
		sp.scale = Vector2(esc, esc)
		var w: float = float(tex.get_width()) * esc
		var h: float = float(tex.get_height()) * esc
		var casa := Node2D.new()
		var folga := 4.0 if float(f["largura_tiles"]) > 0.0 else -2.0
		casa.global_position = Vector2(float(f["porta_x"]) - w * 0.5, r.end.y - h + folga)
		casa.add_child(sp)
		LuzFogo.acender(casa, str(f["sprite"]), Vector2(w, h) * 0.5)
		casa.z_index = 3 + int(r.end.y / 16.0)
		add_child(casa)
		decoracoes.append(casa)

	for pos in mapa.pontos_balcao:
		var bal = Node2D.new()
		bal.global_position = pos
		add_child(bal)
		balcoes.append(bal)

	for item in Estado.itens_chao.get(mapa.nome_mapa, []):
		_criar_solto(item)

	_povoar_monstros()
	ui.preparar_minimapa(mapa)
	_atualizar_tinta()


## Nasce um elenco de monstros conforme a hora: slime de manhã, rato no
## esgoto, e o resto só à noite.
func _povoar_monstros() -> void:
	for m in monstros:
		if is_instance_valid(m):
			m.queue_free()
	monstros.clear()
	_mortos.clear()
	# nasce só uma parte dos pontos: o mapa tem muitos marcadores de
	# propósito, para o elenco variar de dia para dia sem ficar lotado
	# os morcegos da caverna são a exceção: nascem todos os pontos
	var pontos: Array = mapa.pontos_monstro.filter(
		func(p): return str(p["grupo"]) != "m" and not str(p["grupo"]).begins_with("="))
	for p in mapa.pontos_monstro:
		if str(p["grupo"]) == "m" or str(p["grupo"]).begins_with("="):
			_nascer_monstro(str(p["grupo"]), p["pos"])
	if pontos.is_empty():
		return
	pontos.shuffle()
	var limite: int = maxi(1, int(round(float(pontos.size()) * DENSIDADE_MONSTROS)))
	for i in range(mini(limite, pontos.size())):
		_nascer_monstro(str(pontos[i]["grupo"]), pontos[i]["pos"])


func _lista_do_grupo(grupo: String) -> Array:
	if grupo.begins_with("="):
		return [grupo.substr(1)]
	var cfg: Dictionary = MapaMundo.GRUPOS_MONSTRO.get(grupo, {})
	return cfg.get(Relogio.periodo(), [])


func _nascer_monstro(grupo: String, pos: Vector2) -> void:
	var opcoes: Array = _lista_do_grupo(grupo)
	if opcoes.is_empty():
		return
	var id: String = str(opcoes[randi() % opcoes.size()])
	var m = CharacterBody2D.new()
	m.set_script(CenaMonstro)
	m.collision_layer = 4
	m.collision_mask = 1
	m.add_child(_sprite_de(str(Dados.MONSTROS[id]["sprite"])))
	var alerta := Sprite2D.new()
	alerta.name = "Alerta"
	m.add_child(alerta)
	m.add_child(_colisor(Vector2(18, 12), Vector2(0, 9)))
	m.configurar(id, pos)
	# na caverna o dragão dorme acorrentado: só luta se você falar com ele
	m.dormindo = id == "dragao" and mapa.caverna
	m.jogador = jogador
	m.mapa = mapa
	m.set_meta("grupo", grupo)
	m.encostou.connect(_on_monstro_encostou)
	m.sumiu.connect(_on_monstro_sumiu)
	add_child(m)
	monstros.append(m)


## O monstro travou: tira do mapa e agenda o renascimento no lugar dele.
func _on_monstro_sumiu(monstro) -> void:
	if not is_instance_valid(monstro):
		return
	_mortos.append({"grupo": str(monstro.get_meta("grupo", "x")),
		"pos": monstro.origem, "tempo": 8.0})
	monstros.erase(monstro)
	monstro.queue_free()


func _on_periodo_mudou(novo: String) -> void:
	if novo == _periodo_atual:
		return
	_periodo_atual = novo
	if em_combate:
		return
	_povoar_monstros()
	var aviso := {"manha": "A manhã chegou. Os slimes voltaram ao campo.",
		"tarde": "A tarde avança.",
		"noite": "A noite caiu. Coisas piores saíram."}
	Estado.mensagem.emit(str(aviso.get(novo, "")))


func _atualizar_tinta() -> void:
	if mapa.externo:
		tinta.color = Relogio.cor_ambiente()
	elif mapa.caverna:
		tinta.color = Color(0.70, 0.68, 0.72)    # penumbra: as tochas fazem a diferença
	elif mapa.casa:
		# dentro de casa o dia continua correndo, só que mais ameno:
		# a lareira e as janelas seguram a escuridão da noite
		tinta.color = Relogio.cor_ambiente().lerp(Color(1, 1, 1), 0.58)
	else:
		tinta.color = Color(0.56, 0.59, 0.62)


# ------------------------------------------------------------------- LOOP
func _process(delta: float) -> void:
	_atualizar_tinta()
	_processar_respawn(delta)
	# só diálogo, combate e transição param o mundo. Menu aberto NÃO pausa.
	var parado: bool = em_combate or ui.dialogo_aberto or ui.loja_aberta \
		or trocando_mapa or bau_aberto_tela != null
	for m in monstros:
		if is_instance_valid(m):
			m.congelado = parado
	Relogio.pausado = parado
	if parado:
		ui.mostrar_interacao(false)
		return
	_processar_coleta(delta)
	if coletando == null:
		_procurar_interacao()
	_sincronizar_profundidade()
	_atualizar_minimapa()
	_checar_escada()
	_checar_porta()


func _sincronizar_profundidade() -> void:
	jogador.z_index = 5 + int(jogador.global_position.y / 16.0)
	for lista in [monstros, npcs]:
		for n in lista:
			if is_instance_valid(n):
				n.z_index = 4 + int(n.global_position.y / 16.0)


func _atualizar_minimapa() -> void:
	var marcas: Array = []
	for m in monstros:
		if is_instance_valid(m):
			marcas.append({"tile": mapa.tile_em(m.global_position),
				"tipo": "chefe" if Dados.e_chefe(m.id_monstro) else "monstro"})
	for n in npcs:
		if is_instance_valid(n):
			marcas.append({"tile": mapa.tile_em(n.global_position), "tipo": "npc"})
	ui.atualizar_minimapa(mapa.tile_em(jogador.global_position), marcas)


## Entrar e sair do esgoto é livre: basta pisar na escada.
## Portas que levam de um mapa a outro. Entrar guarda onde você estava,
## para a saída te devolver no mesmo lugar — o mundo lá fora continua igual.
func _checar_porta() -> void:
	if trocando_mapa or em_combate:
		return
	var t: Vector2i = mapa.tile_em(jogador.global_position)
	var ch: String = mapa.letra(t.x, t.y)
	# mapa desenhado: a porta é o bloco da casa, da entrada ou da saída
	var em_porta: bool = mapa.portas_tile.has(t) or MapaMundo.PORTAS.has(ch)
	if _porta_travada:
		# só destrava quando o jogador sai de cima da porta
		if not em_porta:
			_porta_travada = false
		return
	if not em_porta:
		return
	if mapa.portas_tile.has(t) and str(mapa.portas_tile[t]) == "":
		return          # saída ainda sem mapa do outro lado: não faz nada
	var destino: String = str(mapa.portas_tile[t]) if mapa.portas_tile.has(t) \
		else str(MapaMundo.PORTAS[ch])
	if mapa.trancas.has(t) and not Estado.marcos.get(mapa.trancas[t], false):
		_porta_travada = true      # avisa uma vez; só de novo se sair e voltar
		Estado.mensagem.emit(AVISO_TRANCADA)
		return
	# "tp:x,y": porta que leva a outro canto do mesmo mapa
	if destino.begins_with("tp:"):
		var xy := destino.substr(3).split(",")
		await _teletransportar(mapa.centro_do_tile(Vector2i(int(xy[0]), int(xy[1]))))
		return
	# saída que aponta para de onde você veio: volta na frente da porta
	if destino == "" or (not _voltas.is_empty() and destino == str(_voltas[-1][0])):
		_sair_da_casa()
	else:
		# na volta você aparece um bloco à frente da porta, nunca em cima dela
		_voltas.append([mapa.nome_mapa, mapa.centro_do_tile(t + Vector2i(0, 1))])
		await _mudar_para(destino, Vector2.ZERO, "Entrando...")


func _teletransportar(pos: Vector2) -> void:
	trocando_mapa = true
	jogador.travado = true
	ui.mostrar_interacao(false)
	await ui.escurecer("Entrando...", 0.45)
	jogador.global_position = pos
	camera.reset_smoothing()
	_porta_travada = true
	await get_tree().process_frame
	await ui.clarear(0.5)
	jogador.travado = false
	trocando_mapa = false


func _sair_da_casa() -> void:
	var volta: Array = _voltas.pop_back() if not _voltas.is_empty() else [MAPA_INICIAL, Vector2.ZERO]
	var destino := str(volta[0])
	var pos: Vector2 = volta[1]
	await _mudar_para(destino, pos, "Saindo...")


func _mudar_para(nome: String, pos: Vector2, aviso: String) -> void:
	trocando_mapa = true
	jogador.travado = true
	ui.mostrar_interacao(false)
	await ui.escurecer(aviso, 0.45)
	_carregar_mapa(nome, true)
	jogador.global_position = pos if pos != Vector2.ZERO else _junto_da_saida()
	camera.reset_smoothing()
	_porta_travada = true
	_atualizar_tinta()
	await get_tree().process_frame
	await ui.clarear(0.5)
	jogador.travado = false
	trocando_mapa = false


## Dentro da casa o jogador aparece logo acima da porta de saída.
func _junto_da_saida() -> Vector2:
	for porta in mapa.portas:
		if str(porta["letra"]) == "s":
			return Vector2(porta["pos"]) - Vector2(0, float(Dados.TAM_TILE))
	return mapa.spawn_jogador


func _checar_escada() -> void:
	if trocando_mapa or em_combate:
		return
	var t: Vector2i = mapa.tile_em(jogador.global_position)
	var ch: String = mapa.letra(t.x, t.y)
	if ch == "E" or ch == "U":
		_trocar_de_mapa()


func _processar_respawn(delta: float) -> void:
	for i in range(_mortos.size() - 1, -1, -1):
		_mortos[i]["tempo"] = float(_mortos[i]["tempo"]) - delta
		if float(_mortos[i]["tempo"]) <= 0.0:
			_nascer_monstro(str(_mortos[i]["grupo"]), _mortos[i]["pos"])
			_mortos.remove_at(i)


# ---------------------------------------------------------------- INTERAÇÃO
func _procurar_interacao() -> void:
	var melhor = null
	var tipo := ""
	var menor := ALCANCE_INTERACAO
	for par in [[recursos, "recurso"], [npcs, "npc"], [baus, "bau"],
			[camas, "cama"], [balcoes, "loja"], [soltos, "solto"], [estatuas, "estatua"]]:
		for alvo in par[0]:
			if not is_instance_valid(alvo):
				continue
			var d: float = jogador.global_position.distance_to(alvo.global_position)
			if str(par[1]) == "recurso" and not alvo.disponivel():
				continue
			# selo já encaixado: a estátua não pede mais nada
			if str(par[1]) == "estatua" and Estado.marcos.get("selo_chefe", false):
				continue
			if d < menor:
				menor = d
				melhor = alvo
				tipo = str(par[1])
	for m in monstros:
		if is_instance_valid(m) and m.dormindo and m.ativo:
			var d: float = jogador.global_position.distance_to(m.global_position)
			if d < ALCANCE_DRAGAO and (melhor == null or d < menor):
				melhor = m
				menor = d
				tipo = "dragao"
	# escadas e construção não são nós, são tiles
	if melhor == null:
		var t: Vector2i = mapa.tile_em(jogador.global_position)
		var ch: String = mapa.letra(t.x, t.y)
		if ch == "E" or ch == "U":
			tipo = "escada"
		elif ch == "h":
			tipo = "construir"
	_alvo_atual = melhor
	_tipo_alvo = tipo
	ui.mostrar_interacao(tipo != "")


func _unhandled_input(evento: InputEvent) -> void:
	if trocando_mapa or em_combate or bau_aberto_tela != null:
		return
	if ui.loja_aberta and not evento.is_action_pressed("cancelar"):
		return
	if evento.is_action_pressed("painel_personagem"):
		ui.alternar_painel("personagem")
	elif evento.is_action_pressed("painel_equipe"):
		ui.alternar_painel("equipe")
	elif evento.is_action_pressed("abrir_mapa"):
		ui.alternar_mapa()
	elif evento.is_action_pressed("jogo_salvar"):
		_salvar_jogo()
	elif evento.is_action_pressed("jogo_carregar"):
		_carregar_jogo()
	elif evento.is_action_pressed("cancelar"):
		if ui.loja_aberta: ui.fechar_loja()
		elif coletando != null: _parar_coleta()
		elif ui.mapa_aberto: ui.fechar_mapa()
		elif ui.dialogo_aberto: ui.fechar_dialogo()
		elif ui.painel_aberto: ui.fechar_painel()
	elif evento.is_action_pressed("interagir"):
		_interagir()


func _interagir() -> void:
	if em_combate or ui.dialogo_aberto or trocando_mapa:
		return
	if ui.mapa_aberto:
		ui.fechar_mapa(); return
	if ui.painel_aberto:
		ui.fechar_painel(); return
	if coletando != null:
		_parar_coleta(); return
	match _tipo_alvo:
		"dragao":
			var alvo = _alvo_atual
			jogador.travado = true
			alvo.acordar()
			ui.abrir_fala("Dragão filhote",
				"As correntes rangem. O filhote abre um olho, ergue o pescoço preso pela coleira de ferro e rosna para você.",
				"Enfrentar o dragão", func(): _on_monstro_encostou(alvo))
		"npc":
			_alvo_atual.virar_para(jogador.global_position)
			# o mercador abre a loja em vez do diálogo de contratação
			if bool(Dados.NPCS[_alvo_atual.id_npc].get("loja", false)):
				ui.abrir_loja()
			else:
				jogador.travado = true
				ui.abrir_dialogo_npc(_alvo_atual)
		"bau":
			_abrir_bau(_alvo_atual)
		"cama":
			_dormir()
		"estatua":
			_usar_estatua(_alvo_atual)
		"solto":
			_pegar_solto(_alvo_atual)
		"loja":
			ui.abrir_loja()
		"recurso":
			_comecar_coleta(_alvo_atual)
		"construir":
			_construir_quarto()


func _salvar_jogo() -> void:
	Estado.salvar()


func _carregar_jogo() -> void:
	if Estado.carregar():
		_carregar_mapa(MAPA_INICIAL, true)


func _fim_do_dialogo() -> void:
	jogador.travado = false


# -------------------------------------------------------------- COLETA
func _comecar_coleta(r) -> void:
	var checagem: Array = r.pode_coletar()
	if not bool(checagem[0]):
		Estado.mensagem.emit(str(checagem[1]))
		return
	coletando = r
	_total_coleta = float(r.dados()["tempo"])
	_tempo_coleta = 0.0
	jogador.travado = true
	ui.mostrar_interacao(false)


func _processar_coleta(delta: float) -> void:
	if coletando == null:
		return
	if not is_instance_valid(coletando):
		_parar_coleta(); return
	_tempo_coleta += delta
	ui.mostrar_progresso(clampf(_tempo_coleta / _total_coleta, 0.0, 1.0))
	if _tempo_coleta < _total_coleta:
		return

	# cada golpe rende por si; o recurso só acaba depois de vários
	var r: Dictionary = coletando.golpear()
	_tempo_coleta = 0.0
	if int(r["qtd"]) > 0:
		Estado.mensagem.emit("+%d %s" % [int(r["qtd"]), coletando.nome()])
	elif bool(r["falhou"]):
		Estado.mensagem.emit("O golpe não rendeu nada.")
	if bool(r["acabou"]):
		if str(r.get("extra", "")) == "maca":
			Estado.mensagem.emit("+1 Maçã")
		Estado.mensagem.emit("Esgotou. Volta daqui a pouco.")
		_parar_coleta()


func _parar_coleta() -> void:
	coletando = null
	jogador.travado = false
	ui.mostrar_progresso(-1.0)


# ------------------------------------------- ESTÁTUA DO DRAGÃO, ITENS NO CHÃO
func _atualizar_estatua(e) -> void:
	var nome := "selo" if Estado.marcos.get("selo_chefe", false) else "vazia"
	var sp: Sprite2D = e.get_node("Sprite2D")
	sp.texture = Dados.carregar_textura("mapa/estatua_dragao_%s.png" % nome)
	sp.hframes = 1


func _usar_estatua(e) -> void:
	if not Estado.remover_item("selo_dragao", 1):
		Estado.mensagem.emit(AVISO_TRANCADA)
		return
	Estado.marcos["selo_chefe"] = true
	_atualizar_estatua(e)
	Estado.mensagem.emit(AVISO_ABERTA)


## Larga o item aos pés do jogador, sem empilhar um em cima do outro.
func _soltar_no_chao(id: String) -> void:
	var base: Vector2 = jogador.global_position + Vector2(0, 8)
	var pos := base
	for passo in [Vector2.ZERO, Vector2(22, 0), Vector2(-22, 0), Vector2(0, 20),
			Vector2(22, 20), Vector2(-22, 20), Vector2(44, 0), Vector2(-44, 0)]:
		var p: Vector2 = base + passo
		var t: Vector2i = mapa.tile_em(p)
		if not mapa.solido(t.x, t.y) and soltos.all(func(s): return s.global_position.distance_to(p) > 16.0):
			pos = p
			break
	var item := {"id": id, "x": pos.x, "y": pos.y}
	if not Estado.itens_chao.has(mapa.nome_mapa):
		Estado.itens_chao[mapa.nome_mapa] = []
	Estado.itens_chao[mapa.nome_mapa].append(item)
	_criar_solto(item)
	Estado.mensagem.emit("Você soltou: %s." % str(Dados.ITENS[id]["nome"]))


func _criar_solto(item: Dictionary) -> void:
	var n := Node2D.new()
	var s := Sprite2D.new()
	s.texture = Dados.carregar_textura(str(Dados.ITENS[str(item["id"])]["sprite"]))
	s.scale = Vector2(0.7, 0.7)
	n.add_child(s)
	n.global_position = Vector2(float(item["x"]), float(item["y"]))
	n.z_index = 4     # no chão: sempre por baixo de quem passa
	n.set_meta("item", item)
	add_child(n)
	soltos.append(n)


func _pegar_solto(n) -> void:
	var item: Dictionary = n.get_meta("item")
	if not Estado.adicionar_item(str(item["id"]), 1):
		return        # mochila cheia: continua no chão
	Estado.itens_chao[mapa.nome_mapa].erase(item)
	soltos.erase(n)
	n.queue_free()
	Estado.mensagem.emit("Pegou: %s." % str(Dados.ITENS[str(item["id"])]["nome"]))


# ------------------------------------------------------- BAÚ, CAMA, ESCADA
func _abrir_bau(b) -> void:
	var chave := str(b.get_meta("chave", ""))
	if Estado.bau_vazio(chave):
		Estado.mensagem.emit("O baú já está vazio.")
		return
	# gera o conteúdo (se for a primeira vez) e abre o menu de retirada
	var fixo: PackedStringArray = b.get_meta("conteudo", PackedStringArray())
	if not fixo.is_empty() and not Estado.baus.has(chave):
		var lista: Array = []
		for item in fixo:
			var partes := item.split(":")
			lista.append({"id": partes[0], "qtd": int(partes[1])})
		Estado.baus[chave] = lista
	Estado.conteudo_bau(chave, bool(b.get_meta("teste", false)), bool(b.get_meta("simples", false)))
	jogador.travado = true
	ui.mostrar_interacao(false)
	var tela = TelaBau.new()
	bau_aberto_tela = tela
	ui.add_child(tela)
	ui.definir_bau(true)
	tela.fechou.connect(_fechou_bau.bind(b))
	tela.abrir(chave)


func _fechou_bau(b) -> void:
	bau_aberto_tela = null
	ui.definir_bau(false)
	jogador.travado = false
	_atualizar_sprite_bau(b)


## Fechado enquanto tiver coisa dentro; aberto quando não sobrar nada.
func _atualizar_sprite_bau(b) -> void:
	var chave := str(b.get_meta("chave", ""))
	var vazio := Estado.bau_vazio(chave)
	b.set_meta("aberto", vazio)
	var sp: Sprite2D = b.get_node("Sprite2D")
	sp.texture = Dados.carregar_textura("mapa/%s%s.png" % [
		str(b.get_meta("modelo", "bau")), "_aberto" if vazio else ""])
	sp.hframes = 1


func _dormir() -> void:
	if not Relogio.e_noite():
		Estado.mensagem.emit("Ainda é dia. Você não tem sono.")
		return
	trocando_mapa = true
	jogador.travado = true
	ui.mostrar_interacao(false)
	await ui.escurecer("Você dormiu...", 0.9)
	Relogio.dormir_ate_amanhecer()
	Estado.restaurar_tudo()
	_povoar_monstros()
	_atualizar_tinta()
	await get_tree().create_timer(0.7).timeout
	await ui.clarear(1.0)
	Estado.mensagem.emit("Você acordou descansado. É o dia %d." % Relogio.dias)
	jogador.travado = false
	trocando_mapa = false


func _trocar_de_mapa() -> void:
	trocando_mapa = true
	jogador.travado = true
	ui.mostrar_interacao(false)
	var destino := "esgoto" if mapa.nome_mapa != "esgoto" else MAPA_INICIAL
	# a troca acontece com a tela já apagada: você clareia já no lugar novo
	await ui.escurecer("Descendo..." if destino == "esgoto" else "Subindo...")
	_carregar_mapa(destino, true)
	await get_tree().process_frame
	await ui.clarear()
	jogador.travado = false
	trocando_mapa = false


func _custo_quarto() -> Array:
	var n := Estado.quartos_total
	return [10 + n * 6, 25 + n * 20, 1 + n * 3]


func _construir_quarto() -> void:
	var custo := _custo_quarto()
	var madeira: int = custo[0]
	var moedas: int = custo[1]
	var nivel: int = custo[2]
	if Estado.nivel("construction") < nivel:
		Estado.mensagem.emit("Precisa de Construção nível %d para o próximo quarto." % nivel); return
	if Estado.contar_item("madeira") < madeira:
		Estado.mensagem.emit("Faltam materiais: %d de madeira." % madeira); return
	if Estado.moedas < moedas:
		Estado.mensagem.emit("Faltam %d moedas." % moedas); return
	Estado.remover_item("madeira", madeira)
	Estado.remover_item("moeda", moedas)
	Estado.quartos_total += 1
	Estado.dar_xp("construction", 90 + Estado.quartos_total * 40)
	Estado.mensagem.emit("Quarto construído! Agora você tem %d quartos." % Estado.quartos_total)
	Estado.equipe_mudou.emit()


func _on_recrutar(id_npc: String) -> void:
	jogador.travado = false
	var custo := int(Dados.NPCS[id_npc].get("condicoes", {}).get("moedas", 0))
	if Estado.moedas < custo or not Estado.tem_quarto_livre():
		Estado.mensagem.emit("As condições mudaram. A contratação não aconteceu."); return
	Estado.remover_item("moeda", custo)
	Estado.recrutar(id_npc)


# --------------------------------------------------------------- COMBATE
## Junta os monstros que estão encostados uns nos outros numa batalha só.
## Vem em bando? Vêm todos de uma vez — até o limite, para não virar
## uma luta impossível. O que passar do limite fica no mapa para depois.
func _grupo_de_batalha(inicial) -> Array:
	var grupo: Array = [inicial]
	var fila: Array = [inicial]
	while not fila.is_empty() and grupo.size() < MAX_POR_BATALHA:
		var atual = fila.pop_front()
		for m in monstros:
			if grupo.size() >= MAX_POR_BATALHA:
				break
			if not is_instance_valid(m) or grupo.has(m):
				continue
			if atual.global_position.distance_to(m.global_position) <= RAIO_GRUPO:
				grupo.append(m)
				fila.append(m)
	return grupo


func _on_monstro_encostou(monstro) -> void:
	if em_combate or trocando_mapa or not is_instance_valid(monstro):
		return
	em_combate = true
	jogador.travado = true
	if coletando != null:
		_parar_coleta()
	ui.mostrar_interacao(false)
	ui.fechar_painel()
	ui.fechar_mapa()
	ui.visible = false

	var grupo := _grupo_de_batalha(monstro)
	var ids: Array = []
	for m in grupo:
		m.ativo = false
		m.congelado = true
		ids.append(m.id_monstro)

	# o encontro: pulsos na tela enquanto tudo esmaece para o preto
	var cortina := await _efeito_encontro(monstro)

	combate = CenaCombate.new()
	add_child(combate)
	combate.terminou.connect(_fim_do_combate.bind(grupo))
	combate.iniciar(ids, _fundo_da_batalha(ids))
	# a batalha aparece por trás da cortina
	var tw := cortina.create_tween()
	tw.tween_property(cortina.get_node("Preto"), "color:a", 0.0, 0.75).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(cortina.queue_free)


## Cenário da batalha: o dragão luta no covil dele; perto de muitas árvores
## a luta é na floresta; no resto, o fundo do mapa (dia ou noite).
func _fundo_da_batalha(ids: Array) -> String:
	if ids.has("dragao"):
		return "combate/fundo_covil.png"
	if mapa.externo:
		var t: Vector2i = mapa.tile_em(jogador.global_position)
		var arvores := 0
		for dy in range(-3, 4):
			for dx in range(-3, 4):
				if mapa.letra(t.x + dx, t.y + dy) == "A":
					arvores += 1
		if arvores >= 7:
			return "combate/fundo_floresta.png"
	return mapa.fundo_batalha()


## ESMAECER + PULSO: três batidas de luz com um tranco de zoom, enquanto a
## tela escurece devagar. Devolve a cortina preta, ainda cobrindo tudo.
func _efeito_encontro(monstro) -> CanvasLayer:
	var cortina := CanvasLayer.new()
	cortina.layer = 40
	add_child(cortina)
	var branco := ColorRect.new()
	branco.name = "Branco"
	branco.color = Color(1.0, 0.97, 0.88, 0.0)
	branco.set_anchors_preset(Control.PRESET_FULL_RECT)
	branco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cortina.add_child(branco)
	var preto := ColorRect.new()
	preto.name = "Preto"
	preto.color = Color(0.0, 0.0, 0.0, 0.0)
	preto.set_anchors_preset(Control.PRESET_FULL_RECT)
	preto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cortina.add_child(preto)

	# faísca de impacto no ponto do encontro
	if is_instance_valid(monstro):
		var faisca := Sprite2D.new()
		faisca.texture = Dados.carregar_textura("efeitos/impacto.png")
		faisca.hframes = 6
		faisca.global_position = (jogador.global_position + monstro.global_position) * 0.5 + Vector2(0, -12)
		faisca.z_index = 200
		faisca.scale = Vector2(0.9, 0.9)
		add_child(faisca)
		var tf := faisca.create_tween()
		tf.tween_method(func(v: float) -> void: faisca.frame = mini(5, int(v)), 0.0, 5.99, 0.5)
		tf.tween_callback(faisca.queue_free)

	var total := 1.55
	var esmaecer := create_tween()
	esmaecer.tween_property(preto, "color:a", 1.0, total) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	var pulsos := create_tween()
	var zoom_base := camera.zoom
	for i in range(3):
		var forca := 1.0 - float(i) * 0.22
		pulsos.tween_property(branco, "color:a", 0.42 * forca, 0.10)
		pulsos.parallel().tween_property(camera, "zoom", zoom_base * (1.0 + 0.09 * forca), 0.10) \
			.set_trans(Tween.TRANS_SINE)
		pulsos.tween_property(branco, "color:a", 0.0, 0.30)
		pulsos.parallel().tween_property(camera, "zoom", zoom_base, 0.30) \
			.set_trans(Tween.TRANS_SINE)
		pulsos.tween_interval(0.08)
	await esmaecer.finished
	pulsos.kill()
	camera.zoom = zoom_base
	branco.color.a = 0.0
	return cortina


func _fim_do_combate(resultado: String, grupo: Array) -> void:
	em_combate = false
	combate = null
	jogador.travado = false
	ui.visible = true

	if resultado == "vitoria":
		for m in grupo:
			if is_instance_valid(m):
				_mortos.append({"grupo": str(m.get_meta("grupo", "x")),
					"pos": m.origem, "tempo": RESPAWN_MONSTRO})
				monstros.erase(m)
				m.queue_free()
		return

	for m in grupo:
		if is_instance_valid(m):
			m.global_position = m.origem
			m.estado = "voltando"
			m.congelado = false

	if resultado == "derrota":
		if mapa.nome_mapa != MAPA_INICIAL:
			_carregar_mapa(MAPA_INICIAL, true)
		else:
			jogador.global_position = mapa.spawn_jogador
		Estado.mensagem.emit("Você acordou em casa.")
		for m in grupo:
			if is_instance_valid(m):
				m.ativo = true
		return

	# fugiu: dá um tempo antes de voltarem a caçar
	await get_tree().create_timer(2.0).timeout
	for m in grupo:
		if is_instance_valid(m):
			m.ativo = true
