extends Control
##============================================================================
## PAINEL DOURADO — a moldura da casa.
##============================================================================
## Todo menu do jogo desenha a sua caixa por aqui: cantos chanfrados, fio de
## ouro duplo e losangos nas quinas. É o que dá a mesma cara para inventário,
## loja, baú, mapa, equipe e a tela de vitória.
##
## Use como FUNDO, atrás do conteúdo:
##     var f := PainelDourado.novo(pos, tam, "INVENTÁRIO")
##     pai.add_child(f)
##============================================================================

const OURO       := Color(0.84, 0.66, 0.28)
const OURO_CLARO := Color(1.00, 0.88, 0.54)
const OURO_ESC   := Color(0.40, 0.28, 0.09)
const FUNDO      := Color(0.125, 0.082, 0.050, 0.99)
const FUNDO_CX   := Color(0.200, 0.137, 0.086, 1.0)
const TEXTO      := Color(0.98, 0.95, 0.88)
const ROTULO     := Color(0.82, 0.73, 0.57)

## Altura reservada ao cabeçalho quando há título.
const ALT_CABECALHO := 38.0

@export var titulo: String = ""
## Moldura fina, para caixas pequenas dentro de um painel maior.
@export var compacto: bool = false


static func novo(pos: Vector2, tam: Vector2, tit: String = "",
		fino: bool = false) -> Control:
	var p = load("res://scripts/painel_dourado.gd").new()
	p.position = pos
	p.size = tam
	p.custom_minimum_size = tam
	p.titulo = tit
	p.compacto = fino
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if compacto:
		caixa(self, r)
	else:
		painel(self, r)
	if titulo != "":
		var y := ALT_CABECALHO - 10.0
		var f := ThemeDB.fallback_font
		var lt := f.get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		# fita azul do kit atravessando o topo da moldura
		var centro := Vector2(r.position.x + r.size.x * 0.5, y - 4.0)
		KitUI.faixa(self, centro, lt + 110.0, 40.0)
		var px := r.position.x + (r.size.x - lt) * 0.5
		var base := KitUI.base_texto(f, 15, centro.y - 20.0 + 40.0 * KitUI.MIOLO_FITA)
		draw_string_outline(f, Vector2(px, base), titulo,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0.03, 0.04, 0.09))
		draw_string(f, Vector2(px, base), titulo,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, OURO_CLARO)


# ======================================================== DESENHO ESTÁTICO
## Moldura cheia: ouro escuro, ouro, ouro escuro, miolo e fio interno.
static func painel(ci: CanvasItem, r: Rect2, _corte: float = 14.0) -> void:
	# madeira escura com aro de ouro: a peça "painel_escuro" do UI KIT
	var fino := 0.85 if minf(r.size.x, r.size.y) > 160.0 else 0.6
	KitUI.desenhar(ci, "painel_escuro", r, fino)


## Caixa interna: um fio de ouro apagado e o miolo mais claro.
static func caixa(ci: CanvasItem, r: Rect2, corte: float = 8.0) -> void:
	quadro(ci, r, 0.0, OURO.lerp(FUNDO, 0.55), corte)
	quadro(ci, r, 1.0, FUNDO_CX, corte)


## Faixa de seção: duas linhas com um vão no meio e losangos nas pontas.
static func cabecalho(ci: CanvasItem, r: Rect2, y: float, _txt: String,
		vao: float = 112.0) -> void:
	var meio := r.position.x + r.size.x * 0.5
	var fim := r.end.x - 26.0
	var ini := r.position.x + 26.0
	var cor := OURO.lerp(FUNDO, 0.4)
	ci.draw_line(Vector2(ini, y), Vector2(meio - vao, y), cor, 1.0)
	ci.draw_line(Vector2(meio + vao, y), Vector2(fim, y), cor, 1.0)
	losango(ci, Vector2(meio - vao + 8.0, y), 4.0, OURO)
	losango(ci, Vector2(meio + vao - 8.0, y), 4.0, OURO)


static func quadro(ci: CanvasItem, r: Rect2, inset: float, cor: Color,
		corte: float = 14.0) -> void:
	ci.draw_colored_polygon(pontos(r, inset, corte), cor)


static func pontos(r: Rect2, inset: float, corte: float = 14.0) -> PackedVector2Array:
	var a := r.position + Vector2(inset, inset)
	var b := r.end - Vector2(inset, inset)
	var c: float = maxf(2.0, corte - inset)
	return PackedVector2Array([
		Vector2(a.x + c, a.y), Vector2(b.x - c, a.y), Vector2(b.x, a.y + c),
		Vector2(b.x, b.y - c), Vector2(b.x - c, b.y), Vector2(a.x + c, b.y),
		Vector2(a.x, b.y - c), Vector2(a.x, a.y + c), Vector2(a.x + c, a.y)])


static func losango(ci: CanvasItem, c: Vector2, raio: float, cor: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, -raio), c + Vector2(raio, 0),
		c + Vector2(0, raio), c + Vector2(-raio, 0)]), cor)


## Caixa vazia com margem, para o PanelContainer que segura o conteúdo
## em cima da moldura.
static func vazio(margem: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	# a moldura de madeira é mais grossa que o fio antigo: mais respiro
	s.set_content_margin_all(margem + 8)
	return s
