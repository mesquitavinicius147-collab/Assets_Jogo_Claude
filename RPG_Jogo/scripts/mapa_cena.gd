@tool
extends Node2D
##============================================================================
## MAPA DESENHADO — a raiz de uma cena de mapa (.tscn).
##
## Esta cena NÃO roda sozinha: ela é o DESENHO. Quem lê e põe para funcionar
## é o scripts/mapa.gd.
##
## Dentro dela:
##   Chao     TileMapLayer com o terreno que você pinta
##   Objetos  tudo que você arrasta (árvore, casa, baú, NPC, monstro...)
##============================================================================
@export var externo: bool = true              ## céu aberto: tem dia e noite
@export var casa: bool = false                ## interior de casa
@export var caverna: bool = false             ## paredes de rocha, sem céu (externo = false)
@export var camara_x: int = 0                 ## coluna onde começa a parede de blocos (0 = não há)
@export_range(8, 200) var largura: int = 56   ## tamanho do mapa, em blocos
@export_range(8, 200) var altura: int = 38
## Letra do terreno usado onde você não pintou nada.
@export var chao_padrao: String = "."
## Imagem pronta que serve de chão (64 px por bloco). Vazio = desenha os blocos.
@export_file("*.png") var fundo_imagem: String = ""
## Paredes que ocupam só parte de um bloco (em unidades do mundo, 32 = 1 bloco).
@export var bloqueios: Array[Rect2] = []
@export var fundo_dia: String = "combate/fundo_campo.png"
@export var fundo_noite: String = "combate/fundo_campo_noite.png"


## ---------------------------------------------------------------------------
## PRÉVIA NO EDITOR: mostra o chão com bordas e montanha, igual ao jogo.
## Os blocos do "Chao" ficam invisíveis (mas continuam pintáveis).
## ---------------------------------------------------------------------------
var _previa: Node2D = null
var _pendente := false


func _ready() -> void:
	if not Engine.is_editor_hint():
		return
	var camada: TileMapLayer = get_node_or_null("Chao")
	if camada == null:
		return
	_previa = load("res://scripts/mapa.gd").new()
	add_child(_previa, false, Node.INTERNAL_MODE_FRONT)
	_previa.z_index = -1
	camada.self_modulate.a = 0.0
	camada.changed.connect(_pedir_previa)
	_pedir_previa()
	# as peças: olha de vez em quando, para acompanhar o que muda no Inspetor
	var relogio := Timer.new()
	relogio.wait_time = 0.5
	relogio.autostart = true
	relogio.timeout.connect(_atualizar_pecas)
	add_child(relogio, false, Node.INTERNAL_MODE_BACK)
	_atualizar_pecas()


func _pedir_previa() -> void:
	if not _pendente:
		_pendente = true
		_atualizar_previa.call_deferred()


func _atualizar_previa() -> void:
	_pendente = false
	_previa.desenhar_previa(self)


func _notification(o_que: int) -> void:
	# a transparência é só da tela do editor: não vai para o arquivo salvo
	var camada: TileMapLayer = get_node_or_null("Chao")
	if camada == null or _previa == null:
		return
	if o_que == NOTIFICATION_EDITOR_PRE_SAVE:
		camada.self_modulate.a = 1.0
	elif o_que == NOTIFICATION_EDITOR_POST_SAVE:
		camada.self_modulate.a = 0.0


const _NPC := {"bren": "soldado", "sera": "maga", "lia": "curandeira",
	"torin": "arqueiro", "mercador": "mercador", "ferreiro": "ferreiro", "aldeao": "aldeao"}
## Um monstro de exemplo para cada força de ponto.
const _MONSTRO := {"facil": "slime_verde", "medio": "goblin", "dificil": "lobo",
	"chefe": "dragao_filhote", "rato": "rato", "morcego": "morcego"}


## Cada peça mostra a mesma figura que vai aparecer no jogo.
func _atualizar_pecas() -> void:
	var caixa := get_node_or_null("Objetos")
	if caixa == null:
		return
	for no in caixa.get_children():
		var sp := no.get_node_or_null("Previa") as Sprite2D
		if sp == null:
			continue
		match no.scene_file_path.get_file().get_basename():
			"ObjNPC":
				_folha(sp, "personagens/npc_%s" % _NPC.get(no.get("quem"), "soldado"))
			"ObjMonstro":
				var esp := str(no.get("especie"))
				_folha(sp, "monstros/%s" % (esp if esp != "" else _MONSTRO.get(no.get("forca"), "slime_verde")))
			"ObjInicio":
				_folha(sp, "personagens/jogador")
			"ObjBau":
				if str(no.get("modelo")) != "":
					_figura(sp, "mapa/%s" % no.get("modelo"))
			"ObjArvore":
				_figura(sp, "mapa/%s" % no.get("especie"))
			"ObjRocha":
				_figura(sp, "mapa/rocha_%s" % no.get("minerio"))
			"ObjEnfeite":
				_figura(sp, "mapa/%s" % no.get("sprite"))
			"ObjCasa":
				_predio(sp, "mapa/%s_fachada" % no.get("modelo"), no.get("largura_tiles"))
			"ObjEntrada":
				_predio(sp, "mapa/%s" % no.get("modelo"), no.get("largura_tiles"))


func _figura(sp: Sprite2D, nome: String) -> void:
	var caminho := "res://assets/sprites/%s.png" % nome
	if ResourceLoader.exists(caminho):
		sp.texture = load(caminho)


## Folha de animação (9 x 4): mostra só o boneco parado, de frente.
func _folha(sp: Sprite2D, nome: String) -> void:
	_figura(sp, nome)
	sp.hframes = 9
	sp.vframes = 4
	sp.frame = 0


## Casa e caverna: mesma conta de tamanho e posição que o jogo usa.
func _predio(sp: Sprite2D, nome: String, largura_tiles: float) -> void:
	_figura(sp, nome)
	if sp.texture == null:
		return
	var folga := 20.0
	if largura_tiles <= 0.0:          # tamanho natural (arte 2x)
		folga = 14.0
		largura_tiles = sp.texture.get_width() / 64.0
	var esc := largura_tiles * 32.0 / float(sp.texture.get_width())
	sp.centered = false
	sp.scale = Vector2(esc, esc)
	sp.position = Vector2(-largura_tiles * 16.0, folga - sp.texture.get_height() * esc)
