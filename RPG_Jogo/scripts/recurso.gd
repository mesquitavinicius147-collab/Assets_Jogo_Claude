extends Node2D
##============================================================================
## RECURSO  —  o motor de coleta. Serve para QUALQUER skill de coleta.
##============================================================================
## Quando é colhido, o sprite E a colisão somem juntos. Antes a colisão era
## do mapa e continuava lá: ficava um quadrado invisível no caminho e o
## botão de interagir aparecia numa árvore que não existia mais.
##============================================================================

const MapaMundo = preload("res://scripts/mapa.gd")

var letra: String = "c"
var tile: Vector2i = Vector2i.ZERO
## Espécie escolhida no editor. Vazia = o tile sorteia (mapas antigos).
var especie: String = ""
var sufixo: String = ""          # "_cav": a versão no tom da caverna
var esgotado: bool = false
var golpes_restantes: int = 4

var _tempo_respawn: float = 0.0
var chave: String = ""          # mapa e bloco: para lembrar o que foi colhido
## O que está esgotado -> relógio (ms) em que volta. Fica fora do nó para o
## toco continuar lá quando você sai de uma casa e o mapa é montado de novo.
static var _voltam: Dictionary = {}

## Chance de cair uma maçã quando a macieira é cortada até o fim.
const CHANCE_MACA := 0.25

@onready var sprite: Sprite2D = $Sprite2D
@onready var forma: CollisionShape2D = $Corpo/Forma


func configurar(l: String, t: Vector2i, pos: Vector2, esp: String = "") -> void:
	letra = l
	tile = t
	especie = esp
	global_position = pos


func _ready() -> void:
	golpes_restantes = int(dados().get("golpes", 4))
	sprite.texture = Dados.carregar_textura(_sprite_base())
	z_index = 4 + int(global_position.y / 16.0)
	set_process(false)


## Árvores não são todas iguais: cada tile sorteia (sempre igual) uma
## espécie. Todas dão madeira do mesmo jeito.
const ARVORES := ["mapa/arvore.png", "mapa/arvore_pinheiro.png",
	"mapa/arvore_macieira.png"]

func _sprite_base() -> String:
	if especie != "":
		return "mapa/%s.png" % especie
	if letra == "A":
		return ARVORES[int(MapaMundo._sorte(tile.x, tile.y, 5) * ARVORES.size()) % ARVORES.size()]
	return str(MapaMundo.LEGENDA[letra]["sprite"]).replace(".png", sufixo + ".png")


func dados() -> Dictionary:
	return MapaMundo.RECURSOS[letra]


func nome() -> String:
	return str(Dados.ITENS[dados()["item"]]["nome"])


## Dá para interagir com ele agora? Enquanto está colhido, não existe.
func disponivel() -> bool:
	return not esgotado


func _process(delta: float) -> void:
	if not esgotado:
		return
	_tempo_respawn -= delta
	if _tempo_respawn <= 0.0:
		_renascer()


func pode_coletar() -> Array:
	if esgotado:
		return [false, ""]
	var d := dados()
	var skill: String = str(d["skill"])
	var exigido: int = int(d["nivel"])
	if Estado.nivel(skill) < exigido:
		return [false, "Você precisa de %s nível %d para isso." %
			[Dados.HABILIDADES[skill]["nome"], exigido]]
	return [true, ""]


## Uma machadada / picaretada. Devolve quanto saiu e se acabou o recurso.
## A COLISÃO NUNCA SOME: no lugar da árvore fica um toco, no lugar da
## rocha fica a pedra vazia. Assim o jogador nunca fica preso dentro dela.
func golpear() -> Dictionary:
	var d := dados()
	if esgotado:
		return {"qtd": 0, "acabou": true, "falhou": false}
	var falhou := randf() < float(d.get("falha", 0.0))
	var qtd := 0 if falhou else 1
	if qtd > 0:
		Estado.dar_xp(str(d["skill"]), int(d["xp"]))
		Estado.adicionar_item(str(d["item"]), qtd)
	golpes_restantes -= 1
	_tremer()
	var extra := ""
	if golpes_restantes <= 0:
		if especie == "arvore_macieira" and randf() < CHANCE_MACA:
			Estado.adicionar_item("maca", 1)
			extra = "maca"
		_esgotar()
		if chave != "":
			_voltam[chave] = Time.get_ticks_msec() + int(float(d["respawn"]) * 1000.0)
	return {"qtd": qtd, "acabou": esgotado, "falhou": falhou, "extra": extra}


## Ao montar o mapa: se este recurso ainda não renasceu, já entra esgotado.
func lembrar(nova_chave: String) -> void:
	chave = nova_chave
	var falta := (int(_voltam.get(chave, 0)) - Time.get_ticks_msec()) / 1000.0
	if falta > 0.0:
		golpes_restantes = 0
		_esgotar()
		_tempo_respawn = falta


func _tremer() -> void:
	var tw := create_tween()
	tw.tween_property(sprite, "position:x", 2.0, 0.05)
	tw.tween_property(sprite, "position:x", -2.0, 0.07)
	tw.tween_property(sprite, "position:x", 0.0, 0.05)


## Esgotou: troca o sprite pelo que fica no lugar e começa a contar o renascer.
func _esgotar() -> void:
	esgotado = true
	var d := dados()
	_tempo_respawn = float(d["respawn"])
	set_process(true)
	var gasto := str(d.get("gasto", ""))
	if gasto != "" and sufixo != "":
		gasto = gasto.replace(".png", sufixo + ".png")
	if letra == "A":
		# cada espécie deixa o próprio toco, na largura do próprio tronco
		gasto = _sprite_base().replace(".png", "_toco.png")
	if gasto != "":
		sprite.texture = Dados.carregar_textura(gasto)
		sprite.hframes = 1
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color(0.94, 0.94, 0.96, 1.0), 0.25)


func _renascer() -> void:
	esgotado = false
	_voltam.erase(chave)
	set_process(false)
	golpes_restantes = int(dados().get("golpes", 4))
	sprite.texture = Dados.carregar_textura(_sprite_base())
	sprite.hframes = 1
	sprite.modulate = Color(1, 1, 1, 1)
	sprite.scale = Vector2(0.78, 0.78)
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2.ONE, 0.32) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
