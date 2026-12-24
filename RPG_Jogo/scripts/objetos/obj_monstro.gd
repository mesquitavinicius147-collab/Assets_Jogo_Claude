extends Node2D
##  PONTO DE MONSTRO — aqui PODE nascer monstro. Nem todo ponto nasce em
##  toda partida (o jogo sorteia uma parte), e a hora do dia decide quem.
##    facil   slime de dia, morcego e aranha à noite
##    medio   nada de dia; morcego, goblin e aranha à noite
##    dificil nada de dia; lobo, esqueleto e mago sombrio à noite
##    chefe   dragão a qualquer hora
##    rato    rato a qualquer hora (esgoto)
##    morcego morcego a qualquer hora (cavernas; nascem todos os pontos)
@export_enum("facil", "medio", "dificil", "chefe", "rato", "morcego") var forca: String = "facil"

## Preencha (ex.: "lobo") para nascer sempre esse monstro, a qualquer hora.
@export var especie: String = ""

const _GRUPO := {"facil": "x", "medio": "y", "dificil": "z", "chefe": "X", "rato": "r", "morcego": "m"}


func dados_do_objeto() -> Dictionary:
	return {"tipo": "monstro", "grupo": "=" + especie if especie != "" else str(_GRUPO.get(forca, "x"))}
