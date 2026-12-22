extends Node2D
##============================================================================
## NPC NO MAPA  —  o personagem que você pode conversar e contratar.
##============================================================================

var id_npc: String = "bren"

@onready var sprite: Sprite2D = $Sprite2D


func configurar(id: String, pos: Vector2) -> void:
	id_npc = id
	global_position = pos

func _ready() -> void:
	var caminho: String = str(Dados.NPCS[id_npc]["sprite"])
	Anim4D.preparar(sprite, caminho)
	z_index = 4 + int(global_position.y / 16.0)


## Parado, ele não se mexe. Só vira (nas quatro direções) para o lado de
## quem vem falar com ele, e fica assim.
func virar_para(ponto: Vector2) -> void:
	Anim4D.aplicar(sprite, ponto - global_position, 0.0, 0)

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
