extends Node2D
##  NPC — personagem que fica no mapa e conversa com o jogador.
@export_enum("bren", "sera", "lia", "torin", "mercador", "ferreiro", "aldeao")
var quem: String = "bren"


func dados_do_objeto() -> Dictionary:
	return {"tipo": "npc", "id": quem}
