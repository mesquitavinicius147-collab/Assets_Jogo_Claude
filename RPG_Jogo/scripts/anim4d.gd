class_name Anim4D
extends RefCounted
##============================================================================
## ANIMAÇÃO EM 4 DIREÇÕES — personagens e monstros.
##============================================================================
## A folha tem 9 colunas e 4 linhas (ferramentas/arte/processar_seres.py):
##   linha 0 = de frente (descendo), 1 = esquerda, 2 = direita, 3 = costas
##   coluna 0 = parado, 1-4 = andando, 5-8 = correndo
## O pé fica no centro do tile, então o Sprite2D centrado já pisa certo.
##============================================================================

const COLUNAS := 9
const LINHAS := 4
const BAIXO := 0
const ESQUERDA := 1
const DIREITA := 2
const CIMA := 3


static func preparar(sp: Sprite2D, caminho: String) -> void:
	sp.texture = Dados.carregar_textura(caminho)
	sp.hframes = COLUNAS
	sp.vframes = LINHAS
	sp.frame_coords = Vector2i(0, BAIXO)
	sp.flip_h = false


## Linha da folha para quem olha na direção `dir`.
static func linha(dir: Vector2) -> int:
	if dir == Vector2.ZERO:
		return BAIXO
	if absf(dir.x) > absf(dir.y) * 0.9:
		return ESQUERDA if dir.x < 0.0 else DIREITA
	return CIMA if dir.y < 0.0 else BAIXO


## fase: contador que avança com o passo (1.0 = um quadro).
## modo: 0 parado, 1 andando, 2 correndo.
static func aplicar(sp: Sprite2D, dir: Vector2, fase: float, modo: int) -> void:
	var l := linha(dir)
	var c := 0
	if modo == 1:
		c = 1 + (int(fase) % 4)
	elif modo == 2:
		c = 5 + (int(fase) % 4)
	sp.frame_coords = Vector2i(c, l)


## Respiração de quem está parado: o peito sobe e desce de leve.
static func respirar(sp: Sprite2D, t: float, forca: float = 0.018) -> void:
	var s := sin(t * 2.4) * forca
	sp.scale = sp.scale.lerp(Vector2(1.0 - s * 0.5, 1.0 + s), 0.25)
