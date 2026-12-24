extends Control
##============================================================================
## MINIMAPA  —  pequeno no canto, e mapa inteiro arrastável na tecla M.
##============================================================================
## O mapa vira uma imagem de 1 pixel por tile, feita uma vez, e depois só é
## ampliada. No modo pequeno ele segue você; no modo completo fica
## centralizado e você arrasta.
##============================================================================

const CORES := {
	".": Color(0.33, 0.52, 0.28), ",": Color(0.26, 0.43, 0.24),
	"t": Color(0.55, 0.42, 0.28), "#": Color(0.38, 0.38, 0.41),
	"~": Color(0.22, 0.43, 0.66), "A": Color(0.17, 0.35, 0.19),
	"c": Color(0.80, 0.51, 0.29), "f": Color(0.66, 0.68, 0.72),
	"o": Color(0.93, 0.80, 0.33), "H": Color(0.73, 0.67, 0.57),
	"h": Color(0.59, 0.42, 0.26), "D": Color(0.85, 0.72, 0.40),
	"C": Color(0.80, 0.35, 0.35), "E": Color(0.62, 0.36, 0.78),
	"U": Color(0.62, 0.36, 0.78), "B": Color(0.95, 0.78, 0.30),
	"p": Color(0.30, 0.29, 0.26), "g": Color(0.24, 0.33, 0.22),
	"n": Color(0.21, 0.20, 0.19), "P": Color(0.33, 0.52, 0.28),
	"Q": Color(0.30, 0.29, 0.26),
	"O": Color(0.36, 0.36, 0.40), "=": Color(0.55, 0.40, 0.28),
	"^": Color(0.44, 0.44, 0.47), "-": Color(0.54, 0.54, 0.54),
	"%": Color(0.62, 0.62, 0.60), "|": Color(0.24, 0.23, 0.27),
	"q": Color(0.62, 0.60, 0.58),
	"@": Color(0.16, 0.30, 0.46), "V": Color(0.55, 0.74, 0.84),
}
const COR_PADRAO := Color(0.30, 0.42, 0.26)

var textura: ImageTexture = null
var largura_tiles: int = 1
var altura_tiles: int = 1

var completo: bool = false
var escala: float = 3.0
var deslocamento: Vector2 = Vector2.ZERO
var pos_jogador: Vector2i = Vector2i.ZERO
var marcas: Array = []        # [{"tile": Vector2i, "tipo": "monstro"/"chefe"/"npc"}]

var _arrastando: bool = false
var _icones: Dictionary = {}


func _ready() -> void:
	# nada do mapa escapa do quadrado: ele se move por dentro da moldura
	clip_contents = true
	_icones = {
		"monstro": Dados.carregar_textura("ui/caveira_branca.png"),
		"chefe": Dados.carregar_textura("ui/caveira_dourada.png"),
		"npc": Dados.carregar_textura("ui/marca_npc.png"),
		"jogador": Dados.carregar_textura("ui/marca_jogador.png"),
	}


func gerar(mapa) -> void:
	largura_tiles = int(mapa.largura)
	altura_tiles = int(mapa.altura)
	var img := Image.create(largura_tiles, altura_tiles, false, Image.FORMAT_RGBA8)
	for y in range(altura_tiles):
		for x in range(largura_tiles):
			img.set_pixel(x, y, CORES.get(mapa.letra(x, y), COR_PADRAO))
	textura = ImageTexture.create_from_image(img)
	if completo:
		# no modo completo a escala se ajusta para o mapa caber inteiro
		escala = floorf(minf((size.x - 24.0) / float(largura_tiles),
			(size.y - 24.0) / float(altura_tiles)))
		escala = maxf(2.0, escala)
	deslocamento = Vector2.ZERO
	queue_redraw()


func _gui_input(evento: InputEvent) -> void:
	if not completo:
		return
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		_arrastando = evento.pressed
	elif evento is InputEventMouseMotion and _arrastando:
		deslocamento += evento.relative
		queue_redraw()


## Canto superior esquerdo do mapa dentro deste controle.
func _origem() -> Vector2:
	var w := float(largura_tiles) * escala
	var h := float(altura_tiles) * escala
	if completo:
		# centralizado; o arraste só desloca a partir daí
		var base := (size - Vector2(w, h)) * 0.5
		var o := base + deslocamento
		var folga := 60.0
		o.x = clampf(o.x, minf(base.x, size.x - w - folga), maxf(base.x, folga))
		o.y = clampf(o.y, minf(base.y, size.y - h - folga), maxf(base.y, folga))
		return o
	# modo pequeno: segue o jogador, e centraliza se o mapa for menor que a janela
	var o2 := size * 0.5 - Vector2(pos_jogador) * escala
	o2.x = (size.x - w) * 0.5 if w <= size.x else clampf(o2.x, size.x - w, 0.0)
	o2.y = (size.y - h) * 0.5 if h <= size.y else clampf(o2.y, size.y - h, 0.0)
	return o2


func centralizar_no_jogador() -> void:
	var w := float(largura_tiles) * escala
	var h := float(altura_tiles) * escala
	deslocamento = size * 0.5 - Vector2(pos_jogador) * escala - (size - Vector2(w, h)) * 0.5
	queue_redraw()


func _draw() -> void:
	if textura == null:
		return
	var w := float(largura_tiles) * escala
	var h := float(altura_tiles) * escala
	var o := _origem()

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.030, 0.042, 0.085, 0.96 if completo else 0.88), true)
	draw_texture_rect(textura, Rect2(o, Vector2(w, h)), false)
	# sombra interna: o mapa parece afundado na moldura
	for i in range(4):
		var a2: float = 0.30 - float(i) * 0.07
		draw_rect(Rect2(float(i), float(i), size.x - float(i) * 2.0, size.y - float(i) * 2.0),
			Color(0.0, 0.0, 0.0, a2), false, 1.0)

	# Todos os marcadores saem do mesmo tamanho, para a leitura ficar igual.
	var lado: float = 20.0 if completo else 15.0
	for m in marcas:
		_marca(o, m["tile"], str(m["tipo"]), lado)
	_marca(o, pos_jogador, "jogador", lado)


func _marca(origem: Vector2, tile: Vector2i, tipo: String, lado: float) -> void:
	var tex: Texture2D = _icones.get(tipo, null)
	if tex == null:
		return
	var centro: Vector2 = origem + Vector2(tile) * escala + Vector2(escala, escala) * 0.5
	draw_texture_rect(tex, Rect2(centro - Vector2(lado, lado) * 0.5, Vector2(lado, lado)), false)
