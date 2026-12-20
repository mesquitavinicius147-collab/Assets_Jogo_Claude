extends Node2D
##============================================================================
## NPC NO MAPA  —  o personagem que você pode conversar e contratar.
##============================================================================

var id_npc: String = "bren"

@onready var sprite: Sprite2D = $Sprite2D

var jogador: Node2D = null
var _olhando: Vector2 = Vector2.DOWN
var _t: float = 0.0

func configurar(id: String, pos: Vector2) -> void:
	id_npc = id
	global_position = pos

func _ready() -> void:
	var caminho: String = str(Dados.NPCS[id_npc]["sprite"])
	Anim4D.preparar(sprite, caminho)
	z_index = 4 + int(global_position.y / 16.0)
	_t = randf() * 5.0


## Parado, respirando. Quando você chega perto, ele vira para você.
func _process(delta: float) -> void:
	_t += delta
	if jogador != null and is_instance_valid(jogador):
		var v: Vector2 = jogador.global_position - global_position
		if v.length() < 88.0:
			_olhando = v
		elif fmod(_t, 7.0) < delta:
			_olhando = [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN][randi() % 4]
	Anim4D.aplicar(sprite, _olhando, 0.0, 0)
	Anim4D.respirar(sprite, _t)

func dados() -> Dictionary:
	return Dados.NPCS[id_npc]

func nome() -> String:
	return dados()["nome"]

## Verifica cada condição de contratação. Devolve:
## {"pode": bool, "motivo": String}  — motivo indica QUAL condição falhou.
func checar_condicoes() -> Dictionary:
	var c: Dictionary = dados().get("condicoes", {})
	if bool(c.get("moradia", false)) and not Estado.tem_quarto_livre():
		return {"pode": false, "motivo": "recusa_moradia"}
	if Estado.moedas < int(c.get("moedas", 0)):
		return {"pode": false, "motivo": "recusa_moedas"}
	for skill in c.get("nivel", {}).keys():
		if Estado.nivel(skill) < int(c["nivel"][skill]):
			return {"pode": false, "motivo": "recusa_nivel"}
	return {"pode": true, "motivo": "aceita"}

func custo() -> int:
	return int(dados().get("condicoes", {}).get("moedas", 0))
