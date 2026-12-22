extends Node2D
##  ROCHA COM MINÉRIO — dá minério na Mineração. Vira rocha vazia e renasce.
##  Cobre é nível 1, ferro nível 10, ouro nível 25.
@export_enum("cobre", "ferro", "ouro") var minerio: String = "cobre"

const _LETRA := {"cobre": "c", "ferro": "f", "ouro": "o"}


func dados_do_objeto() -> Dictionary:
	return {"tipo": "recurso", "letra": str(_LETRA.get(minerio, "c")), "especie": ""}
