@tool
extends Node2D
##============================================================================
## MAPA — as REGRAS do mundo: o que bloqueia, o que se colhe, o que a porta
## faz, como o chão combina com o vizinho, que monstro nasce a que hora.
##
## O DESENHO do mapa não mora aqui. Vem de uma cena .tscn que o Samuel
## pinta no editor do Godot (carregar_cena). Os mapas antigos, ainda em
## texto, vivem em mapas_texto.gd e continuam funcionando (carregar).
##============================================================================
const MapasTexto = preload("res://scripts/mapas_texto.gd")
const TAM := 32    # o mesmo de Dados.TAM_TILE (o editor não carrega o Dados)
const MAPAS := MapasTexto.MAPAS

const LEGENDA := {
	".": {"sprite": "mapa/grama.png",        "solido": false},
	",": {"sprite": "mapa/grama_escura.png", "solido": false},
	"t": {"sprite": "mapa/terra.png",        "solido": false},
	"G": {"sprite": "mapa/terra_batida.png", "solido": false},
	"m": {"sprite": "mapa/calcamento_musgo.png", "solido": false},
	"b": {"sprite": "mapa/areia.png",        "solido": false},
	"R": {"sprite": "mapa/cascalho.png",     "solido": false},
	"u": {"sprite": "mapa/lama.png",         "solido": false},
	"l": {"sprite": "mapa/ponte.png",        "solido": false},
	"#": {"sprite": "mapa/pedra.png",        "solido": true},
	"~": {"sprite": "mapa/agua.png",         "solido": true},
	"A": {"sprite": "mapa/arvore.png",       "solido": true,  "chao": "mapa/grama.png"},
	"c": {"sprite": "mapa/rocha_cobre.png",  "solido": true,  "chao": "mapa/terra.png"},
	"f": {"sprite": "mapa/rocha_ferro.png",  "solido": true,  "chao": "mapa/terra.png"},
	"o": {"sprite": "mapa/rocha_ouro.png",   "solido": true,  "chao": "mapa/terra.png"},
	"H": {"sprite": "mapa/parede_casa.png",  "solido": true},
	"h": {"sprite": "mapa/piso_madeira.png", "solido": false},
	"D": {"sprite": "mapa/piso_madeira.png", "solido": false},
	"C": {"sprite": "mapa/cama.png",         "solido": true,  "chao": "mapa/piso_madeira.png"},
	"E": {"sprite": "mapa/escada_desce.png", "solido": false},
	"B": {"sprite": "mapa/bau.png",          "solido": true,  "chao": "mapa/grama.png"},
	"T": {"sprite": "mapa/bau.png",          "solido": true,  "chao": "mapa/piso_madeira.png"},
	"L": {"sprite": "mapa/parede_loja.png",  "solido": true},
	"k": {"sprite": "mapa/piso_loja.png",    "solido": false},
	"J": {"sprite": "mapa/balcao.png",       "solido": true,  "chao": "mapa/piso_loja.png"},
	"p": {"sprite": "mapa/piso_esgoto.png",  "solido": false},
	"g": {"sprite": "mapa/agua_esgoto.png",  "solido": true},
	"n": {"sprite": "mapa/cano_esgoto.png",  "solido": true},
	"U": {"sprite": "mapa/escada_sobe.png",  "solido": false},
	"Q": {"sprite": "mapa/piso_esgoto.png",  "solido": false},

	# ---- interiores de casa
	"w": {"sprite": "mapa/parede_interna.png",  "solido": true},
	"W": {"sprite": "mapa/janela.png",          "solido": true},
	"Y": {"sprite": "mapa/janela_loja.png",     "solido": true},
	"q": {"sprite": "mapa/piso_pedra_casa.png", "solido": false},
	"_": {"sprite": "mapa/tapete.png",          "solido": false},
	"M": {"sprite": "mapa/movel_mesa.png",      "solido": true},
	"i": {"sprite": "mapa/movel_cadeira.png",   "solido": true},
	"F": {"sprite": "mapa/movel_lareira.png",   "solido": true},
	"S": {"sprite": "mapa/movel_estante.png",   "solido": true},
	"j": {"sprite": "mapa/barril.png",          "solido": true},
	"K": {"sprite": "mapa/prateleira_pocoes.png", "solido": true},
	"a": {"sprite": "mapa/movel_armario.png",   "solido": true},
	"v": {"sprite": "mapa/movel_vaso.png",      "solido": true},
	"N": {"sprite": "mapa/movel_pia.png",       "solido": true},
	# ---- portas que levam de um mapa a outro
	# ---- caverna (ver Assets/Tilesets/GERAR_CAVERNA.md)
	"O": {"sprite": "mapa/cav_chao.png",        "solido": false},
	"=": {"sprite": "mapa/cav_trilho.png",      "solido": false},
	"^": {"sprite": "mapa/cav_camara.png",      "solido": false},
	"-": {"sprite": "mapa/cav_plataforma.png",  "solido": false},
	"%": {"sprite": "mapa/cav_escada.png",      "solido": false},
	"|": {"sprite": "mapa/cav_degrau_borda.png", "solido": true},
	"@": {"sprite": "mapa/cav_agua.png",        "solido": true},
	"V": {"sprite": "mapa/cav_cascata.png",     "solido": true},
	"d": {"sprite": "mapa/porta.png",           "solido": false},
	"e": {"sprite": "mapa/porta.png",           "solido": false},
	"s": {"sprite": "mapa/porta_aberta.png",    "solido": false},
}
const CHAO_PADRAO := "mapa/grama.png"
const CHAO_ESGOTO := "mapa/piso_esgoto.png"

# Letras que viram nó próprio (recurso, baú, cama, escada): o mapa só
# desenha o chão embaixo delas.
## Para onde cada porta leva. "s" é a saída: volta de onde você veio.
const PORTAS := {"d": "casa_jogador", "e": "casa_loja", "s": ""}

## Quem invade quem na borda. Prioridade maior cobre a menor: a grama
## avança sobre a terra, a terra sobre a pedra, e tudo sobre a água.
## Só entram aqui os terrenos que têm peça de borda desenhada.
const TERRENO := {
	"mapa/agua.png":            ["", 0],
	"mapa/cav_agua.png":        ["", 0],
	"mapa/cav_chao.png":        ["", 2],
	"mapa/cav_camara.png":      ["", 2],
	"mapa/cav_plataforma.png":  ["", 2],
	"mapa/cav_escada.png":      ["", 2],
	"mapa/agua_esgoto.png":     ["", 0],
	"mapa/pedra.png":           ["pedra", 1],
	"mapa/piso_esgoto.png":     ["piso_esgoto", 2],
	"mapa/piso_loja.png":       ["piso_loja", 2],
	"mapa/piso_madeira.png":    ["", 2],
	"mapa/piso_pedra_casa.png": ["", 2],
	"mapa/tapete.png":          ["", 2],
	"mapa/areia.png":           ["areia", 2],
	"mapa/cascalho.png":        ["", 2],
	"mapa/lama.png":            ["", 2],
	"mapa/ponte.png":           ["", 2],
	"mapa/calcamento_musgo.png": ["calcamento", 4],
	"mapa/terra_batida.png":    ["terra", 3],
	"mapa/terra.png":           ["terra", 3],
	"mapa/grama_escura.png":    ["grama_escura", 5],
	"mapa/grama.png":           ["grama", 6],
}

## Letras que são terreno por si (a água não é piso, mas é terreno).
const TERRENO_LETRA := {"~": "mapa/agua.png", "g": "mapa/agua_esgoto.png",
	"@": "mapa/cav_agua.png",
	"#": "mapa/pedra.png"}

const LADOS := [[0, -1, "cima"], [0, 1, "baixo"], [-1, 0, "esq"], [1, 0, "dir"]]
const QUINAS := [[-1, -1, "qce"], [1, -1, "qcd"], [-1, 1, "qbe"], [1, 1, "qbd"]]

const COM_NO_PROPRIO := ["c", "f", "o", "A", "B", "C", "T"]

## Letras que SÃO piso. Tudo que fica em cima — baú, NPC, cano, árvore,
## escada — herda o piso de quem está à volta, em vez de um chão fixo.
## É isso que evita mercador em cima de grama dentro da loja.
const PISO := {
	".": "mapa/grama.png", ",": "mapa/grama_escura.png",
	"t": "mapa/terra.png", "h": "mapa/piso_madeira.png",
	"G": "mapa/terra_batida.png", "m": "mapa/calcamento_musgo.png",
	"b": "mapa/areia.png", "R": "mapa/cascalho.png",
	"u": "mapa/lama.png", "l": "mapa/ponte.png",
	"D": "mapa/piso_madeira.png", "k": "mapa/piso_loja.png",
	"p": "mapa/piso_esgoto.png", "Q": "mapa/piso_esgoto.png",
	"q": "mapa/piso_pedra_casa.png",
	"O": "mapa/cav_chao.png", "^": "mapa/cav_camara.png",
	"-": "mapa/cav_plataforma.png", "%": "mapa/cav_escada.png",
}

## `golpes` = quantas vezes dá para bater antes de esgotar; cada golpe
## rende 1 item. `falha` é a chance de sair com a mão vazia naquele golpe.
## `gasto` é o que fica no lugar até renascer.
const RECURSOS := {
	"c": {"skill": "mining",      "nivel": 1,  "xp": 18, "item": "minerio_cobre",
		"tempo": 1.3, "respawn": 32.0, "golpes": 4, "falha": 0.10,
		"gasto": "mapa/rocha_ferro_vazia.png"},
	"f": {"skill": "mining",      "nivel": 10, "xp": 35, "item": "minerio_ferro",
		"tempo": 1.7, "respawn": 38.0, "golpes": 5, "falha": 0.10,
		"gasto": "mapa/rocha_ferro_vazia.png"},
	"o": {"skill": "mining",      "nivel": 25, "xp": 85, "item": "minerio_ouro",
		"tempo": 2.2, "respawn": 46.0, "golpes": 5, "falha": 0.10,
		"gasto": "mapa/rocha_ferro_vazia.png"},
	"A": {"skill": "woodcutting", "nivel": 1,  "xp": 20, "item": "madeira",
		"tempo": 1.4, "respawn": 300.0, "golpes": 4, "falha": 0.0,     # 5 min (MAPA.md)
		"gasto": "mapa/arvore_toco.png"},
}

# Que monstros nascem em cada ponto, conforme a hora do dia.
# "manha" e "tarde" de dia, "noite" depois das 18h.
const GRUPOS_MONSTRO := {
	"x": {"manha": ["slime_verde", "slime_azul"],
		"tarde": ["slime_verde", "slime_azul"], "noite": ["morcego", "aranha"]},
	"y": {"manha": [], "tarde": [], "noite": ["morcego", "goblin", "aranha"]},
	"z": {"manha": [], "tarde": [], "noite": ["lobo", "esqueleto", "mago_sombrio"]},
	"X": {"manha": ["dragao"], "tarde": ["dragao"], "noite": ["dragao"]},
	"m": {"manha": ["morcego"], "tarde": ["morcego"], "noite": ["morcego"]},
	"r": {"manha": ["rato"], "tarde": ["rato"], "noite": ["rato"]},
}
const NPCS_MAPA := {"1": "bren", "2": "sera", "3": "lia", "4": "torin", "5": "mercador"}

var nome_mapa: String = "mundo"
var largura: int = 1
var altura: int = 1
var externo: bool = true
var casa: bool = false          # interior de casa: a luz entra pelas janelas
var caverna: bool = false       # paredes de rocha, sem céu
var camara_x: int = 0           # a partir desta coluna a parede é de blocos cortados
var grade: Array = []
var spawn_jogador := Vector2.ZERO
var pontos_monstro: Array = []
var pontos_npc: Array = []
var pontos_bau: Array = []
var chao_grade: Array = []      # piso já resolvido, um por tile
var portas: Array = []         # [{"pos", "tile", "letra"}]
var bordas_grade: Array = []   # peças de transição já escolhidas, por tile
var pontos_recurso: Array = []
var pontos_cama: Array = []
var pontos_balcao: Array = []
var escadas: Array = []          # {"pos": Vector2, "tipo": "desce"/"sobe"}
var _texturas: Dictionary = {}
var _corpo: StaticBody2D = null
## Móveis altos (estante, lareira, armário...) viram nós próprios, para o
## jogador poder passar ATRÁS deles. O mapa só desenha o chão embaixo.
var objetos_altos: Array = []     # [{"pos": Vector2, "sprite": String}]
## Fachadas das casas no mundo: a imagem inteira da casa por cima do bloco.
var fachadas: Array = []          # [{"sprite", "rect": Rect2, "porta_x": float}]
## Blocos que bloqueiam sem serem terreno: o corpo da casa, o maciço de
## rocha da entrada de caverna. Ficam fora do desenho, para o chão que você
## pintou continuar aparecendo embaixo.
var solidos_extra: Dictionary = {}   # Vector2i -> true
var passagem: Dictionary = {}        # Vector2i -> true: piso de ponte/cais sobre a água
## Portas de mapa desenhado: em que bloco pisar e para onde vai.
var portas_tile: Dictionary = {}     # Vector2i -> nome do mapa ("" = voltar)
var trancas: Dictionary = {}         # Vector2i -> marco que destranca a porta
var _fundo_dia: String = "combate/fundo_campo.png"
var _fundo_noite: String = "combate/fundo_campo_noite.png"
var _de_cena: bool = false
## Mapa feito sobre uma imagem pronta: ela é o chão, a grade só diz onde bloqueia.
var fundo_imagem: String = ""
var bloqueios: Array = []        # Rect2: paredes que ocupam só parte de um bloco
var _fachadas_cena: Array = []     # casas/entradas vindas da cena
var _altos_cena: Array = []        # enfeites vindos da cena
var _tem_agua: bool = false
var _onda: int = 0
var _relogio_agua: float = 0.0

## Variações de chão, escolhidas por tile (sempre a mesma no mesmo lugar).
const VARIACOES := {
	"mapa/grama.png": [["mapa/grama_flores.png", 0.10], ["mapa/grama_pedrinhas.png", 0.10]],
	"mapa/grama_escura.png": [["mapa/grama_escura_folhas.png", 0.22]],
	"mapa/piso_esgoto.png": [["mapa/piso_esgoto_musgo.png", 0.25], ["mapa/grade_esgoto.png", 0.03]],
	"mapa/piso_madeira.png": [["mapa/piso_madeira2.png", 0.35]],
}
## Pontes e cais: arraste um enfeite com este nome. "blocos" é onde dá para
## andar (a partir do bloco do nó); "muretas" têm colisão e "frente" é a altura
## da mureta que passa na frente do personagem (em unidades, do centro do bloco).
const PONTES := {
	"ponte_madeira": {"blocos": Rect2i(-2, -1, 5, 2), "frente": 8.0,
		"muretas": [Rect2(-82, -42, 164, 4), Rect2(-82, 6, 164, 4)]},
	# ponte de pedra da caverna: 11 blocos, anda-se em cima do trilho
	"ponte_pedra": {"blocos": Rect2i(-5, -1, 11, 3), "frente": 16.0,
		"muretas": [Rect2(-176, -34, 352, 4), Rect2(-176, 24, 352, 4)]},
	"cais_pesca": {"blocos": Rect2i(-1, -1, 4, 2), "frente": 16.0,
		"muretas": [Rect2(-36, -50, 116, 4), Rect2(-36, 14, 116, 4), Rect2(78, -50, 4, 68)]},
}
## Enfeites soltos na grama do mundo (não bloqueiam a passagem).
const ENFEITES := ["mapa/tufo.png", "mapa/arbusto_flores.png", "mapa/cogumelos.png",
	"mapa/pedrinhas.png", "mapa/samambaia.png", "mapa/cogumelos_vermelhos.png",
	"mapa/tufo.png", "mapa/arbusto.png"]
var _enfeites: Array = []          # [{"pos": Vector2, "sprite": String}]


func _ready() -> void:
	z_index = -100


## Esvazia tudo que um mapa produz. Os dois jeitos de carregar usam isto.
func _zerar() -> void:
	pontos_monstro.clear(); pontos_npc.clear(); pontos_bau.clear()
	pontos_recurso.clear(); pontos_cama.clear(); pontos_balcao.clear()
	escadas.clear(); portas.clear(); grade.clear()
	solidos_extra.clear(); portas_tile.clear(); passagem.clear()
	trancas.clear()
	_fachadas_cena.clear(); _altos_cena.clear()


## ---------------------------------------------------------------------------
## CARREGAR UM MAPA DE TEXTO (formato antigo, mapas ainda não convertidos)
## ---------------------------------------------------------------------------
func carregar(nome: String) -> void:
	nome_mapa = nome
	_de_cena = false
	fundo_imagem = ""
	bloqueios = []
	var cfg: Dictionary = MAPAS[nome]
	largura = int(cfg["largura"])
	altura = int(cfg["altura"])
	externo = bool(cfg["externo"])
	casa = bool(cfg.get("casa", false))
	caverna = false
	camara_x = 0
	_fundo_dia = str(cfg.get("fundo_dia", "combate/fundo_campo.png"))
	_fundo_noite = str(cfg.get("fundo_noite", "combate/fundo_campo_noite.png"))
	_zerar()
	var linhas := str(cfg["ascii"]).strip_edges().split("\n")
	for y in range(linhas.size()):
		var linha: String = linhas[y]
		var fila: Array = []
		for x in range(largura):
			fila.append(linha[x] if x < linha.length() else ("p" if not externo else "."))
		grade.append(fila)
		for x in range(largura):
			var ch: String = fila[x]
			var pos := centro_do_tile(Vector2i(x, y))
			if ch == "P" or ch == "Q":
				spawn_jogador = pos
			elif GRUPOS_MONSTRO.has(ch):
				pontos_monstro.append({"pos": pos, "grupo": ch})
			elif NPCS_MAPA.has(ch):
				pontos_npc.append({"pos": pos, "id": NPCS_MAPA[ch]})
			elif ch == "B":
				pontos_bau.append({"pos": pos, "teste": false})
			elif ch == "T":
				pontos_bau.append({"pos": pos, "teste": true})
			elif ch == "C":
				pontos_cama.append(pos)
			elif ch == "J":
				pontos_balcao.append(pos)
			elif ch == "E":
				escadas.append({"pos": pos, "tipo": "desce"})
			elif ch == "U":
				escadas.append({"pos": pos, "tipo": "sobe"})
			elif PORTAS.has(ch):
				portas.append({"pos": pos, "tile": Vector2i(x, y), "letra": ch})
			if RECURSOS.has(ch):
				pontos_recurso.append({"pos": pos, "tile": Vector2i(x, y), "letra": ch})
	_montar_chao()
	_montar_bordas()
	_montar_colisao()
	_montar_extras()
	_refazer_desenho()


## ---------------------------------------------------------------------------
## CARREGAR UM MAPA DESENHADO  (res://mapas/*.tscn)
## ---------------------------------------------------------------------------
## A cena traz o terreno pintado no TileMapLayer "Chao" e as peças
## arrastadas dentro do nó "Objetos". Daqui para a frente o jogo trata o
## mapa exatamente como antes: as regras não mudam, só a origem do desenho.
func carregar_cena(caminho: String) -> void:
	var pack: PackedScene = load(caminho)
	if pack == null:
		push_error("Mapa não encontrado: " + caminho)
		return
	var raiz: Node2D = pack.instantiate()
	nome_mapa = caminho.get_file().get_basename()
	_de_cena = true
	fundo_imagem = str(raiz.get("fundo_imagem"))
	bloqueios = raiz.get("bloqueios").duplicate()
	largura = int(raiz.get("largura"))
	altura = int(raiz.get("altura"))
	externo = bool(raiz.get("externo"))
	casa = bool(raiz.get("casa"))
	caverna = bool(raiz.get("caverna"))
	camara_x = int(raiz.get("camara_x"))
	_fundo_dia = str(raiz.get("fundo_dia"))
	_fundo_noite = str(raiz.get("fundo_noite"))
	var padrao := str(raiz.get("chao_padrao"))
	if padrao == "":
		padrao = "."
	_zerar()

	_ler_terreno(raiz, padrao)
	_guardar_entradas(raiz)

	# ---- peças arrastadas
	var caixa := raiz.get_node_or_null("Objetos")
	if caixa != null:
		for no in caixa.get_children():
			if no is Node2D and no.has_method("dados_do_objeto"):
				_ler_objeto(no as Node2D, no.call("dados_do_objeto"))

	raiz.queue_free()
	_liberar_portas()
	_chao_das_pontes()
	_montar_chao()
	_montar_bordas()
	_montar_colisao()
	_montar_extras()
	_refazer_desenho()


## Os blocos "l" são as tábuas antigas. Onde o mapa tem ponte ou cais novo,
## o chão volta a ser o que está acima (água e areia) e o desenho vai por cima.
func _chao_das_pontes() -> void:
	if not _altos_cena.any(func(o): return PONTES.has(str(o["sprite"]).get_file().get_basename())):
		return
	for y in range(1, grade.size()):
		for x in range(largura):
			if grade[y][x] == "l":
				grade[y][x] = grade[y - 1][x]


## O bloco em frente a cada porta nunca tem obstáculo, para ninguém sair
## de um lugar e ficar preso numa árvore ou numa pedra.
func _liberar_portas() -> void:
	for t: Vector2i in portas_tile:
		if str(portas_tile[t]) == "":
			continue
		var frente := t + Vector2i(0, 1)
		solidos_extra.erase(frente)
		pontos_recurso = pontos_recurso.filter(func(r): return r["tile"] != frente)


## O terreno pintado no TileMapLayer vira a grade de letras.
func _ler_terreno(raiz: Node, padrao: String) -> void:
	for y in range(altura):
		var fila: Array = []
		for x in range(largura):
			fila.append(padrao)
		grade.append(fila)
	var camada: TileMapLayer = raiz.get_node_or_null("Chao")
	if camada == null:
		return
	for c in camada.get_used_cells():
		if c.x < 0 or c.y < 0 or c.x >= largura or c.y >= altura:
			continue
		var d: TileData = camada.get_cell_tile_data(c)
		if d == null:
			continue
		var l := str(d.get_custom_data("letra"))
		if l != "":
			grade[c.y][c.x] = l


## Prévia do chão dentro do editor: desenha igual ao jogo, sem colisão.
func desenhar_previa(raiz: Node) -> void:
	largura = int(raiz.get("largura"))
	altura = int(raiz.get("altura"))
	externo = bool(raiz.get("externo"))
	casa = bool(raiz.get("casa"))
	caverna = bool(raiz.get("caverna"))
	camara_x = int(raiz.get("camara_x"))
	var padrao := str(raiz.get("chao_padrao"))
	fundo_imagem = str(raiz.get("fundo_imagem"))
	_zerar()
	_ler_terreno(raiz, padrao if padrao != "" else ".")
	_guardar_entradas(raiz)
	_chao_das_pontes()
	_montar_chao()
	_montar_bordas()
	_montar_extras()
	queue_redraw()


## No editor não há Dados: carrega direto, em metade do tamanho (arte 2x).
func _tex_editor(caminho: String) -> Texture2D:
	var t := load("res://assets/sprites/" + caminho) as Texture2D
	if t == null:
		return null
	var it := ImageTexture.create_from_image(t.get_image())
	it.set_size_override(Vector2i(t.get_width() / 2, t.get_height() / 2))
	return it


## Traduz uma peça do editor para o que o jogo já sabe usar.
func _ler_objeto(no: Node2D, d: Dictionary) -> void:
	var tl := tile_em(no.position)
	var pos := centro_do_tile(tl)
	match str(d.get("tipo", "")):
		"inicio":
			spawn_jogador = pos
		"recurso":
			pontos_recurso.append({"pos": pos, "tile": tl,
				"letra": str(d["letra"]), "especie": str(d.get("especie", ""))})
		"bau":
			pontos_bau.append({"pos": pos, "teste": bool(d.get("teste", false)),
				"simples": bool(d.get("simples", true)),
				"modelo": str(d.get("modelo", "")), "conteudo": d.get("conteudo", PackedStringArray())})
		"npc":
			pontos_npc.append({"pos": pos, "id": str(d["id"])})
		"monstro":
			pontos_monstro.append({"pos": pos, "grupo": str(d["grupo"])})
		"enfeite":
			_altos_cena.append({"pos": pos, "sprite": str(d["sprite"])})
			if PONTES.has(str(d["sprite"]).get_file().get_basename()):
				var area: Rect2i = PONTES[str(d["sprite"]).get_file().get_basename()]["blocos"]
				for dy in range(area.size.y):
					for dx in range(area.size.x):
						passagem[tl + area.position + Vector2i(dx, dy)] = true
			if bool(d.get("bloqueia", false)):
				solidos_extra[tl] = true
				if str(d["sprite"]).get_file().get_basename() == "altar_cav":
					solidos_extra[tl + Vector2i.LEFT] = true
					solidos_extra[tl + Vector2i.RIGHT] = true
		"saida":
			var bl := int(d.get("bl", 2))
			var ba := int(d.get("ba", 2))
			for dy in range(ba):
				for dx in range(bl):
					portas_tile[Vector2i(tl.x + dx, tl.y + dy)] = str(d.get("destino", ""))
		"casa":
			_ler_predio(tl, d)


## Casa ou entrada de caverna: a imagem inteira por cima, o bloco atrás
## sólido, e a porta no bloco onde você pôs o nó.
func _ler_predio(tl: Vector2i, d: Dictionary) -> void:
	var bl := int(d.get("bl", 6))
	var ba := int(d.get("ba", 4))
	var x0 := tl.x - int(bl / 2)
	var y0 := tl.y - ba + 1
	for dy in range(ba):
		for dx in range(bl):
			var c := Vector2i(x0 + dx, y0 + dy)
			if c == tl:
				continue          # a porta fica livre
			if c.x < 0 or c.y < 0 or c.x >= largura or c.y >= altura:
				continue
			solidos_extra[c] = true
	var destino := str(d.get("destino", ""))
	if destino != "":
		portas_tile[tl] = destino
	if str(d.get("tranca", "")) != "":
		trancas[tl] = str(d["tranca"])
	var tt := float(TAM)
	_fachadas_cena.append({
		"largura_tiles": float(d.get("largura_tiles", 7.0)),   # 0 = tamanho natural
		"sprite": str(d["sprite"]),
		# a porta do chefe é desenhada no pé da parede, acima de quem entra
		"rect": Rect2(float(x0) * tt, float(y0 - (1 if str(d["sprite"]).ends_with("entrada_chefe.png") else 0)) * tt,
				float(bl) * tt, float(ba) * tt),
		"porta_x": (float(tl.x) + 0.5) * tt})


func letra(x: int, y: int) -> String:
	if y < 0 or y >= grade.size() or x < 0 or x >= largura:
		return "#"
	return grade[y][x]


func solido(x: int, y: int) -> bool:
	if solidos_extra.has(Vector2i(x, y)):
		return true
	if passagem.has(Vector2i(x, y)):
		return false
	return bool(LEGENDA.get(letra(x, y), {}).get("solido", false))


## Colisão que PERTENCE ao mapa. Árvore, rocha, baú e cama ficam de fora:
## cada um tem corpo próprio, que pode sumir junto com o sprite quando
## o recurso é colhido.
func solido_do_mapa(x: int, y: int) -> bool:
	if solidos_extra.has(Vector2i(x, y)):
		return true
	if passagem.has(Vector2i(x, y)):
		return false
	var ch := letra(x, y)
	if COM_NO_PROPRIO.has(ch):
		return false
	return bool(LEGENDA.get(ch, {}).get("solido", false))


func tile_em(pos: Vector2) -> Vector2i:
	return Vector2i(int(floor(pos.x / TAM)), int(floor(pos.y / TAM)))


func centro_do_tile(t: Vector2i) -> Vector2:
	return Vector2(t.x * TAM + TAM * 0.5,
			t.y * TAM + TAM * 0.5)


func tamanho_px() -> Vector2:
	return Vector2(largura * TAM, altura * TAM)


func fundo_batalha() -> String:
	if externo and Relogio.e_noite():
		return _fundo_noite
	return _fundo_dia


## Junta tiles sólidos em faixas horizontais para criar poucas formas grandes.
func _montar_colisao() -> void:
	if _corpo != null and is_instance_valid(_corpo):
		_corpo.queue_free()
	_corpo = StaticBody2D.new()
	_corpo.name = "ColisaoMundo"
	_corpo.collision_layer = 1
	_corpo.collision_mask = 0
	add_child(_corpo)
	var formas := 0
	for y in range(grade.size()):
		var x := 0
		while x < largura:
			if not solido_do_mapa(x, y):
				x += 1
				continue
			var inicio := x
			while x < largura and solido_do_mapa(x, y):
				x += 1
			var larg := x - inicio
			var forma := RectangleShape2D.new()
			forma.size = Vector2(larg * TAM, TAM)
			var cs := CollisionShape2D.new()
			cs.shape = forma
			cs.position = Vector2((inicio + larg * 0.5) * TAM, (y + 0.5) * TAM)
			_corpo.add_child(cs)
			formas += 1
	for r: Rect2 in bloqueios:
		var parte := RectangleShape2D.new()
		parte.size = r.size
		var no := CollisionShape2D.new()
		no.shape = parte
		no.position = r.get_center()
		_corpo.add_child(no)
		formas += 1
	print("[mapa] %s: %d formas de colisão" % [nome_mapa, formas])


## Resolve o piso de cada tile uma vez só, para o desenho ficar barato.
func _montar_chao() -> void:
	chao_grade.clear()
	var padrao := CHAO_PADRAO if externo else CHAO_ESGOTO
	if caverna:
		padrao = "mapa/cav_chao.png"
	for y in range(grade.size()):
		var linha: Array = []
		for x in range(largura):
			linha.append(_resolver_chao(x, y, padrao))
		chao_grade.append(linha)


## O piso de um tile: o seu próprio, se ele for piso. Senão, o que manda
## na vizinhança, procurando em anéis cada vez maiores.
func _resolver_chao(x: int, y: int, padrao: String) -> String:
	var ch: String = grade[y][x]
	if ch == "#" and externo:      # o alto da montanha é grama
		return CHAO_PADRAO
	if PISO.has(ch):
		return str(PISO[ch])
	for raio in [1, 2, 3]:
		var contagem: Dictionary = {}
		for dy in range(-raio, raio + 1):
			for dx in range(-raio, raio + 1):
				if maxi(absi(dx), absi(dy)) != raio:
					continue
				var nx: int = x + dx
				var ny: int = y + dy
				if nx < 0 or ny < 0 or ny >= grade.size() or nx >= largura:
					continue
				var viz: String = grade[ny][nx]
				if not PISO.has(viz):
					continue
				# os vizinhos de lado pesam mais que os das quinas
				var peso: int = 3 if (dx == 0 or dy == 0) else 1
				var nome: String = str(PISO[viz])
				contagem[nome] = int(contagem.get(nome, 0)) + peso
		if not contagem.is_empty():
			var melhor := ""
			var qt := -1
			for k in contagem.keys():
				if int(contagem[k]) > qt:
					qt = int(contagem[k])
					melhor = str(k)
			return melhor
	var info: Dictionary = LEGENDA.get(ch, {})
	var fixo := str(info.get("chao", ""))
	return fixo if fixo != "" else padrao


## Terreno de um tile, para efeito de transição.
func _terreno_em(x: int, y: int) -> Array:
	var ch: String = grade[y][x]
	var piso: String = str(TERRENO_LETRA.get(ch, chao_grade[y][x]))
	return TERRENO.get(piso, ["", 2])


## Decide, uma vez só, quais peças de borda cada tile recebe.
func _montar_bordas() -> void:
	bordas_grade.clear()
	for y in range(grade.size()):
		var linha: Array = []
		for x in range(largura):
			linha.append(_bordas_de(x, y))
		bordas_grade.append(linha)


func _bordas_de(x: int, y: int) -> Array:
	var ch: String = grade[y][x]
	# borda só em chão e água; em cima de móvel ou parede não faz sentido
	if not (PISO.has(ch) or TERRENO_LETRA.has(ch)):
		return []
	# parede e paredão: nada escorre por cima deles
	if ch == "#":
		return []
	var meu: Array = _terreno_em(x, y)
	var saida: Array = []
	for lista in [LADOS, QUINAS]:
		for d in lista:
			var nx: int = x + int(d[0])
			var ny: int = y + int(d[1])
			if nx < 0 or ny < 0 or ny >= grade.size() or nx >= largura:
				continue
			var viz: Array = _terreno_em(nx, ny)
			if str(viz[0]) == "" or int(viz[1]) <= int(meu[1]):
				continue
			saida.append([int(viz[1]), "mapa/borda_%s_%s.png" % [str(viz[0]), str(d[2])]])
	saida.sort_custom(func(a, b): return a[0] < b[0])
	return saida.map(func(a): return a[1])


func _tex(caminho: String) -> Texture2D:
	if not _texturas.has(caminho):
		_texturas[caminho] = _tex_editor(caminho) if Engine.is_editor_hint() \
				else Dados.carregar_textura(caminho)
	return _texturas[caminho]


## Número fixo por tile, para variar o chão sem mudar a cada quadro.
static func _sorte(x: int, y: int, sal: int = 0) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (sal * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	return float(absi(h) % 10000) / 10000.0


func _montar_extras() -> void:
	objetos_altos.clear()
	fachadas.clear()
	_enfeites.clear()
	_tem_agua = false
	# o que veio da cena desenhada entra de volta depois da varredura
	objetos_altos.append_array(_altos_cena)
	fachadas.append_array(_fachadas_cena)
	var blocos := {}      # letra -> [x0, y0, x1, y1]
	for y in range(grade.size()):
		for x in range(largura):
			var ch: String = grade[y][x]
			if ch == "~" or ch == "g" or ch == "@" or ch == "V":
				_tem_agua = true
			if ch == "H" or ch == "L":
				var b: Array = blocos.get(ch, [x, y, x, y])
				blocos[ch] = [mini(b[0], x), mini(b[1], y), maxi(b[2], x), maxi(b[3], y)]
			var info: Dictionary = LEGENDA.get(ch, {})
			if info.has("sprite") and not COM_NO_PROPRIO.has(ch) and not PISO.has(ch) \
					and not TERRENO_LETRA.has(ch):
				var t := _tex(str(info["sprite"]))
				if t != null and t.get_height() > 40:
					objetos_altos.append({"pos": centro_do_tile(Vector2i(x, y)), "sprite": str(info["sprite"])})
			if externo and (ch == "." or ch == ",") and _sorte(x, y, 7) < 0.06:
				_enfeites.append({"pos": centro_do_tile(Vector2i(x, y)),
					"sprite": ENFEITES[int(_sorte(x, y, 9) * ENFEITES.size()) % ENFEITES.size()]})
	# a casa do jogador (H, porta d) e a loja (L, porta e)
	for ch in blocos.keys():
		var b: Array = blocos[ch]
		var porta := "d" if ch == "H" else "e"
		var px := (float(b[0]) + float(b[2]) + 1.0) * 0.5
		for x in range(int(b[0]), int(b[2]) + 1):
			if letra(x, int(b[3])) == porta:
				px = float(x) + 0.5
		var t := float(TAM)
		fachadas.append({
			"largura_tiles": 7.3 if ch == "H" else 9.4,
			"sprite": "mapa/casa_jogador_fachada.png" if ch == "H" else "mapa/casa_loja_fachada.png",
			"rect": Rect2(float(b[0]) * t, float(b[1]) * t, float(b[2] - b[0] + 1) * t, float(b[3] - b[1] + 1) * t),
			"porta_x": px * t})


## ---------------------------------------------------------------------------
## O CHÃO É PINTADO UMA VEZ SÓ
## ---------------------------------------------------------------------------
## Redesenhar milhares de tiles e pedras o tempo todo deixava o jogo travado.
## Agora o mapa inteiro é "fotografado" para uma imagem quando carrega (duas,
## se houver água: os dois quadros da onda) e o jogo só mostra a foto.
var _fotos: Array = []          # [Sprite2D, Sprite2D]
var _estudios: Array = []       # os SubViewport que guardam as imagens


func _refazer_desenho() -> void:
	for n in _fotos + _estudios:
		n.queue_free()
	_fotos.clear()
	_estudios.clear()
	_onda = 0
	_relogio_agua = 0.0
	if Engine.is_editor_hint():
		queue_redraw()      # no editor desenha direto
		return
	var px := tamanho_px()
	var escala := minf(2.0, 8192.0 / maxf(px.x, px.y))
	for quadro in (2 if _tem_agua else 1):
		var estudio := SubViewport.new()
		estudio.size = Vector2i(px * escala)
		estudio.disable_3d = true
		estudio.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		estudio.render_target_update_mode = SubViewport.UPDATE_ONCE
		var pintor := Node2D.new()
		pintor.draw.connect(_pintar.bind(pintor, quadro))
		estudio.add_child(pintor)
		add_child(estudio)
		estudio.canvas_transform = Transform2D(0.0, Vector2(escala, escala), 0.0, Vector2.ZERO)
		_estudios.append(estudio)
		var foto := Sprite2D.new()
		foto.texture = estudio.get_texture()
		foto.centered = false
		foto.scale = Vector2.ONE / escala
		foto.visible = quadro == 0
		add_child(foto)
		_fotos.append(foto)


func _process(delta: float) -> void:
	# a água ondula: alterna entre as duas fotos devagar
	if _fotos.size() < 2:
		return
	_relogio_agua += delta
	if _relogio_agua >= 0.7:
		_relogio_agua = 0.0
		_onda = 1 - _onda
		_fotos[0].visible = _onda == 0
		_fotos[1].visible = _onda == 1


## Escolhe a textura de chão do tile, com variação e água animada.
func _chao_de(x: int, y: int, chao: String, onda: int) -> String:
	if chao == "mapa/agua.png":
		return "mapa/agua2.png" if (onda + int(_sorte(x, y, 3) * 2.0)) % 2 == 1 else chao
	if chao == "mapa/cav_agua.png":
		return "mapa/cav_agua2.png" if (onda + int(_sorte(x, y, 3) * 2.0)) % 2 == 1 else chao
	var v: Array = VARIACOES.get(chao, [])
	if v.is_empty():
		return chao
	var r := _sorte(x, y, 1)
	var acc := 0.0
	for par in v:
		acc += float(par[1])
		if r < acc:
			return str(par[0])
	return chao


## Pisos de laje são uma textura grande (8x8 blocos) para não repetir a cada bloco.
const GRANDES := {"mapa/cav_chao.png": "cav_chao_grande",
	"mapa/cav_camara.png": "cav_camara_grande",
	"mapa/cav_plataforma.png": "cav_plataforma_grande"}


func _lajes(tela: CanvasItem, chao: String, x: int, y: int) -> void:
	var tex := _tex("mapa/%s.png" % GRANDES[chao])
	# as texturas vêm em metade do tamanho: 1 bloco = 32 px
	tela.draw_texture_rect_region(tex, Rect2(x * TAM, y * TAM, TAM, TAM),
			Rect2((x % 8) * TAM, (y % 8) * TAM, TAM, TAM))


## TRILHO: a peça certa (reta, curva, T, cruzamento, batente) sai dos vizinhos.
func _mascara_trilho(x: int, y: int) -> int:
	var m := 0
	var bit := 1
	for d in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
		var v: Vector2i = Vector2i(x, y) + d
		if letra(v.x, v.y) == "=" or (d.y == 0 and passagem.has(v)):
			m |= bit
		bit *= 2
	return m


## Pedrinhas na beira da água, para o rio não terminar em linha reta.
func _margens(tela: CanvasItem) -> void:
	# como grama, areia e água na vila: aqui é chão de pedra, areia escura e rio
	var t := float(TAM)
	for dx in [-1, 1]:
		for y in range(grade.size()):
			for x in range(largura):
				if grade[y][x] != "@":
					continue
				var viz := letra(x + dx, y)
				if viz == "@" or viz == "V" or viz == "#":
					continue
				var borda := (x + (1 if dx > 0 else 0)) * t
				for py in range(y * TAM, (y + 1) * TAM, 2):
					var seca := 16.0 + sin(py / 17.0 + x) * 5.0 + sin(py / 6.5) * 2.0
					var molhada := 4.0 + sin(py / 11.0 + 2.0 * x) * 2.0
					_faixa_h(tela, borda, borda + dx * (seca + 3.0), py, Color8(72, 64, 62))
					_faixa_h(tela, borda, borda + dx * seca, py, Color8(102, 87, 74))
					_faixa_h(tela, borda - dx * molhada, borda + dx * 3.0, py, Color8(62, 56, 58))
					_faixa_h(tela, borda - dx * (molhada + 2.0), borda - dx * molhada, py, Color8(96, 122, 134))
					if _sorte(x, py, 31) < 0.45:
						var px: float = borda + dx * _sorte(x, py, 32) * seca
						tela.draw_rect(Rect2(px, py, 2, 2),
								Color8(122, 108, 92) if _sorte(x, py, 33) < 0.6 else Color8(66, 58, 56))


func _faixa_h(tela: CanvasItem, a: float, b: float, y: float, cor: Color) -> void:
	tela.draw_rect(Rect2(minf(a, b), y, absf(b - a), 2), cor)


## A plataforma do chefe: muro de pedra em volta, na mesma alvenaria da sala.
func _sombras_plataforma(tela: CanvasItem) -> void:
	var t := float(TAM)
	var alv: Texture2D = null
	for y in range(grade.size()):
		for x in range(largura):
			var ch: String = grade[y][x]
			var p := Vector2(x * t, y * t)
			if ch == "|":
				if letra(x - 1, y) == "-" or letra(x + 1, y) == "-":
					_muro_lado(tela, p, y)
				else:          # frente: face de tijolos com a pedra de coroamento
					if alv == null:
						alv = _tex("mapa/cav_muro_frente.png")
					tela.draw_texture_rect_region(alv, Rect2(p, Vector2(t, t)),
							Rect2((x % 4) * t, 0, t, t))
					tela.draw_rect(Rect2(p + Vector2(0, t), Vector2(t, 7)), Color(0.06, 0.05, 0.08, 0.55))
			elif ch == "%" and (letra(x, y - 1) == "-" or letra(x, y - 2) == "-"):
				if letra(x - 1, y) != "%":
					_muro_lado(tela, p - Vector2(22, 0), y, 12.0)
				if letra(x + 1, y) != "%":
					_muro_lado(tela, p + Vector2(22, 0), y, 12.0)


func _muro_lado(tela: CanvasItem, p: Vector2, y: int, larg: float = 20.0) -> void:
	var x0 := (TAM - larg) * 0.5
	tela.draw_rect(Rect2(p + Vector2(x0 - 2, 0), Vector2(larg + 4, TAM)), Color8(56, 53, 64))
	for k in 2:
		_pedra_coroa(tela, Rect2(p + Vector2(x0, k * 16 + 1), Vector2(larg, 14)), y + k)


func _pedra_coroa(tela: CanvasItem, r: Rect2, n: int) -> void:
	tela.draw_rect(r.grow(1), Color8(56, 53, 64))
	var luz := 1.0 if n % 2 == 0 else 0.88
	tela.draw_texture_rect(_tex("mapa/cav_moldura.png"), r, false, Color(luz, luz, luz))


## A SALA DO CHEFE é toda reta e alinhada aos blocos: o chão, a parede do fundo
## (3 blocos de altura) e UMA pedra de moldura em cada bloco vizinho, sem buraco
## nos cantos. Embaixo da entrada não vai moldura: é por ali que se volta.
func _sala_chefe(tela: CanvasItem) -> void:
	var t := float(TAM)
	var dentro := {}
	var fundo_y := 0          # última linha de piso (a entrada)
	var topo := {}            # coluna -> primeira linha de piso
	for y in range(grade.size()):
		for x in range(camara_x, largura):
			if str(grade[y][x]) != "#":
				dentro[Vector2i(x, y)] = true
				fundo_y = maxi(fundo_y, y)
				if not topo.has(x):
					topo[x] = y
	var face := {}
	for x: int in topo:
		for k in [1, 2, 3]:
			face[Vector2i(x, int(topo[x]) - k)] = k
	var boca := {}            # colunas da entrada, abertas embaixo
	for x: int in topo:
		if dentro.has(Vector2i(x, fundo_y)):
			boca[x] = true
	var parede := _tex("mapa/cav_parede_sala.png")
	for y in range(grade.size()):
		for x in range(camara_x, largura):
			var c := Vector2i(x, y)
			var r := Rect2(x * t, y * t, t, t)
			if dentro.has(c):
				continue
			if face.has(c):
				tela.draw_texture_rect_region(parede, r,
						Rect2((x % 6) * t, (3 - int(face[c])) * t, t, t))
				continue
			tela.draw_rect(r, Montanha.ESCURO)
			if y > fundo_y and (boca.has(x) or boca.has(x - 1) or boca.has(x + 1)):
				continue
			for dy in [-1, 0, 1]:
				var achou := false
				for dx in [-1, 0, 1]:
					var v: Vector2i = c + Vector2i(dx, dy)
					achou = achou or dentro.has(v) or face.has(v)
				if achou:
					_pedra_coroa(tela, r.grow(-1), x + y)
					break
	# o chão da entrada some no escuro: passagem de volta
	for x: int in boca:
		for i in range(16):
			tela.draw_rect(Rect2(x * t, (fundo_y - 1) * t + i * 4, t, 4),
					Color(Montanha.ESCURO, pow(i / 15.0, 1.6)))


## A cachoeira desce pela parede do fundo, no lugar pintado com "V"; o começo
## dela fica escondido atrás de um monte de pedras.
func _cascata(tela: CanvasItem, onda: int) -> void:
	var x0 := largura
	var y0 := grade.size()
	var x1 := -1
	var y1 := -1
	for y in range(grade.size()):
		for x in range(largura):
			if grade[y][x] == "V":
				x0 = mini(x0, x); y0 = mini(y0, y)
				x1 = maxi(x1, x); y1 = maxi(y1, y)
	if x1 < 0:
		return
	# o pé da queda cai dentro do rio: água por baixo da espuma
	var agua := _tex("mapa/cav_agua.png" if onda == 0 else "mapa/cav_agua2.png")
	for y in range(y1 - 2, y1 + 1):
		for x in range(x0, x1 + 1):
			tela.draw_texture(agua, Vector2(x * TAM, y * TAM))
	var cima := y0 * TAM - 48.0
	tela.draw_texture_rect(_tex("mapa/cav_cascata%d.png" % onda),
			Rect2(x0 * TAM, cima, (x1 - x0 + 1) * TAM, (y1 + 1) * TAM - cima), false)
	var pedras := _tex("mapa/cav_cascata_pedras.png")
	var meio := (x0 + x1 + 1) * TAM * 0.5
	tela.draw_texture(pedras, Vector2(meio - pedras.get_width() * 0.5, cima - 30.0))


## A montanha a céu aberto é desenhada por scripts/montanha.gd.
const Montanha = preload("res://scripts/montanha.gd")
var _entradas: Array = []       # posições das cavernas: o pé fica reto ali


func _guardar_entradas(raiz: Node) -> void:
	_entradas.clear()
	var caixa := raiz.get_node_or_null("Objetos")
	if caixa == null:
		return
	for no in caixa.get_children():
		if no is Node2D and no.scene_file_path.ends_with("ObjEntrada.tscn"):
			_entradas.append((no as Node2D).position)


func _e_parede(ch: String) -> bool:
	return ch == "w" or ch == "#" or ch == "n" or ch == "W" or ch == "Y"


## Desenha a textura centrada no tile (objeto mais alto sobe para cima).
func _desenhar_no_tile(tela: CanvasItem, tex: Texture2D, p: Vector2) -> void:
	var t := float(TAM)
	var tam := tex.get_size()
	tela.draw_texture(tex, p + Vector2(t, t) * 0.5 - tam * 0.5)


func _draw() -> void:
	if Engine.is_editor_hint() and not grade.is_empty():
		_pintar(self, 0)


## Desenha o mapa todo na tela pedida. `onda` é o quadro da água.
func _pintar(tela: CanvasItem, onda: int) -> void:
	var t := float(TAM)
	if fundo_imagem != "":
		# fica guardada: a "foto" só é tirada no quadro seguinte
		if not _texturas.has(fundo_imagem):
			_texturas[fundo_imagem] = load(fundo_imagem)
		tela.draw_texture_rect(_texturas[fundo_imagem], Rect2(Vector2.ZERO, tamanho_px()), false)
		return
	var esgoto := not externo and not casa
	for y in range(grade.size()):
		for x in range(largura):
			var ch: String = grade[y][x]
			var info: Dictionary = LEGENDA.get(ch, {})
			var p := Vector2(x * t, y * t)
			var chao: String = str(chao_grade[y][x])
			if GRANDES.has(chao):
				_lajes(tela, chao, x, y)
			elif chao != "":
				tela.draw_texture(_tex(_chao_de(x, y, chao, onda)), p)
			if caverna and (ch == "=" or ch == "#" or ch == "V"):
				pass          # trilho, rocha, cascata e água têm desenho próprio
			elif info.has("sprite") and not COM_NO_PROPRIO.has(ch) and not PISO.has(ch):
				var spr := str(info["sprite"])
				if ch == "~":
					spr = _chao_de(x, y, spr, onda)
				elif ch == "w":
					# só a parede que dá para o chão mostra a face; o resto é topo
					spr = "mapa/parede_topo.png" if _e_parede(letra(x, y + 1)) else "mapa/parede_interna.png"
				elif ch == "#":
					if esgoto:
						spr = "mapa/esgoto_topo.png" if _e_parede(letra(x, y + 1)) else "mapa/parede_esgoto.png"
					elif externo:
						spr = ""          # desenhada depois, por Montanha
				elif ch == "J":
					var e := letra(x - 1, y) == "J"
					var d := letra(x + 1, y) == "J"
					spr = "mapa/balcao.png" if (e and d) else ("mapa/balcao_esq.png" if d else "mapa/balcao_dir.png")
				var tx: Texture2D = _tex(spr) if spr != "" else null
				if tx != null and tx.get_height() <= 40:
					_desenhar_no_tile(tela, tx, p)
			# primeiro todas as sombrinhas, depois todos os preenchimentos
			for b in bordas_grade[y][x]:
				if not "/borda_areia" in str(b):      # areia não tem contorno
					tela.draw_texture(_tex(str(b).replace("/borda_", "/filete_")), p)
			for b in bordas_grade[y][x]:
				tela.draw_texture(_tex(str(b)), p)
	if externo:
		Montanha.new().desenhar(tela, grade,
				largura, grade.size(), _entradas)
	if caverna:
		_margens(tela)
		_sombras_plataforma(tela)
		for y in range(grade.size()):
			for x in range(largura):
				if grade[y][x] == "=":
					tela.draw_texture(_tex("mapa/cav_trilho_%d.png" % _mascara_trilho(x, y)),
							Vector2(x * t, y * t))
		var rocha := Montanha.new()
		rocha.caverna = true
		rocha.reto_desde = float(camara_x) * t if camara_x > 0 else INF
		rocha.desenhar(tela, grade, largura, grade.size(), _entradas)
		if camara_x > 0:
			_sala_chefe(tela)
		_cascata(tela, onda)
	for e in _enfeites:
		_desenhar_no_tile(tela, _tex(str(e["sprite"])), Vector2(e["pos"]) - Vector2(t, t) * 0.5)
