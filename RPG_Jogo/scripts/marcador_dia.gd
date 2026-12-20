extends Control

const PainelDourado = preload("res://scripts/painel_dourado.gd")
##============================================================================
## MARCADOR DE PERÍODO  —  a "bússola" do dia, no topo da tela.
##============================================================================
## A barra cobre as 24 horas começando às 6h, então a leitura sai na ordem
## natural: manhã, tarde, noite. O ponteiro vermelho anda com os minutos.
##============================================================================

const LARGURA := 460.0
const ALTURA := 16.0
const INICIO := 6.0           # a barra começa às 6h

# faixa: [hora_inicio, hora_fim, cor, icone]
const FAIXAS := [
	[6.0, 12.0, Color(0.95, 0.77, 0.22), "ui/ic_sol.png"],
	[12.0, 18.0, Color(0.91, 0.51, 0.18), "ui/ic_sol_tarde.png"],
	[18.0, 30.0, Color(0.17, 0.25, 0.48), "ui/ic_lua.png"],
]

var _icones: Array = []


func _ready() -> void:
	custom_minimum_size = Vector2(LARGURA, 40.0)
	for f in FAIXAS:
		_icones.append(Dados.carregar_textura(str(f[3])))
	set_process(true)


func _process(_d: float) -> void:
	queue_redraw()


func _x_da_hora(h: float) -> float:
	var t: float = fposmod(h - INICIO, 24.0) / 24.0
	return t * LARGURA


func _draw() -> void:
	var y := 14.0
	var mold := PainelDourado
	var moldura := Rect2(-4.0, y - 4.0, LARGURA + 8.0, ALTURA + 8.0)
	draw_rect(Rect2(-3.0, y - 2.0, LARGURA + 8.0, ALTURA + 8.0), Color(0, 0, 0, 0.42), true)
	mold.quadro(self, moldura, 0.0, mold.OURO_ESC, 6.0)
	mold.quadro(self, moldura, 1.5, mold.OURO, 6.0)
	mold.quadro(self, moldura, 3.0, Color(0.047, 0.060, 0.115), 6.0)
	for i in range(FAIXAS.size()):
		var f: Array = FAIXAS[i]
		var x0 := _x_da_hora(float(f[0]))
		var x1 := LARGURA if i == FAIXAS.size() - 1 else _x_da_hora(float(f[1]))
		draw_rect(Rect2(x0, y, x1 - x0, ALTURA), f[2], true)
		draw_rect(Rect2(x0, y, x1 - x0, ALTURA * 0.4), Color(1, 1, 1, 0.14), true)
		if i > 0:
			draw_line(Vector2(x0, y), Vector2(x0, y + ALTURA), Color(0, 0, 0, 0.4), 1.0)
	# losangos de ouro nas duas pontas, iguais aos dos painéis
	mold.losango(self, Vector2(-4.0, y + ALTURA * 0.5), 4.0, mold.OURO_CLARO)
	mold.losango(self, Vector2(LARGURA + 4.0, y + ALTURA * 0.5), 4.0, mold.OURO_CLARO)

	# ícones sobrepostos, no meio de cada faixa
	for i in range(FAIXAS.size()):
		var f: Array = FAIXAS[i]
		var x0 := _x_da_hora(float(f[0]))
		var x1 := LARGURA if i == FAIXAS.size() - 1 else _x_da_hora(float(f[1]))
		var tex: Texture2D = _icones[i]
		if tex != null:
			var cx := (x0 + x1) * 0.5 - float(tex.get_width()) * 0.5
			draw_texture(tex, Vector2(cx, y + ALTURA * 0.5 - float(tex.get_height()) * 0.5))

	# ponteiro vermelho
	# Ponteiro: UMA figura só (cabeça e haste no mesmo polígono), senão
	# a seta e a barrinha parecem duas peças correndo atrás uma da outra.
	var px := _x_da_hora(Relogio.hora)
	var topo := y - 8.0
	var base := y + ALTURA + 5.0
	var forma := PackedVector2Array([
		Vector2(px - 6.5, topo), Vector2(px + 6.5, topo), Vector2(px + 1.6, topo + 8.0),
		Vector2(px + 1.6, base), Vector2(px - 1.6, base), Vector2(px - 1.6, topo + 8.0)])
	var contorno := PackedVector2Array(forma)
	contorno.append(forma[0])
	draw_colored_polygon(forma, Color(1.00, 0.88, 0.54))
	draw_polyline(contorno, Color(0.26, 0.18, 0.05), 1.6)

	# dia, pequeno acima
	var fonte := ThemeDB.fallback_font
	var txt := "DIA %d" % Relogio.dias
	var lw := fonte.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_string_outline(fonte, Vector2(LARGURA * 0.5 - lw * 0.5, 10.0), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color(0, 0, 0, 0.8))
	draw_string(fonte, Vector2(LARGURA * 0.5 - lw * 0.5, 10.0), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.00, 0.88, 0.54))
