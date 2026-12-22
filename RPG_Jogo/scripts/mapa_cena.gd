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
@export_range(8, 200) var largura: int = 56   ## tamanho do mapa, em blocos
@export_range(8, 200) var altura: int = 38
## Letra do terreno usado onde você não pintou nada.
@export var chao_padrao: String = "."
@export var fundo_dia: String = "combate/fundo_campo.png"
@export var fundo_noite: String = "combate/fundo_campo_noite.png"
