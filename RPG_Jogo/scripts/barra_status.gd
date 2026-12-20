extends Control

const PainelDourado = preload("res://scripts/painel_dourado.gd")
##============================================================================
## BARRA DE STATUS  —  ícone, trilho segmentado e número ao lado.
##============================================================================
## Desenhada à mão em vez de montada com Panel + ProgressBar: assim o
## tamanho dos segmentos, a borda e o brilho ficam exatamente iguais em
## todas as barras, sem depender de tema.
##============================================================================

var larg_trilho: float = 168.0
var alt_trilho: float = 15.0
var segmentos: int = 12
var recuo_icone: float = 30.0

var valor: float = 1.0
var maximo: float = 1.0
var cor: Color = Color(0.86, 0.24, 0.28)
var cor_clara: Color = Color(1.0, 0.52, 0.52)
var icone: Texture2D = null
var mostrar_numero: bool = true

var suavizar: bool = true
var _iniciado: bool = false
var _suave: float = 1.0


func montar(caminho_icone: String, c: Color, c_clara: Color) -> void:
	if caminho_icone != "":
		icone = Dados.carregar_textura(caminho_icone)
	else:
		recuo_icone = 0.0
	cor = c
	cor_clara = c_clara
	custom_minimum_size = Vector2(larg_trilho + recuo_icone + 96.0, 24.0)
	set_process(true)


func definir(v: float, m: float) -> void:
	valor = v
	maximo = maxf(1.0, m)
	# na primeira vez (e quando a barra não é de suavizar) ela já nasce no
	# valor certo, em vez de encher e descer na frente do jogador
	if not _iniciado or not suavizar:
		_suave = clampf(valor / maximo, 0.0, 1.0)
		_iniciado = true
	queue_redraw()


func _process(delta: float) -> void:
	var alvo := clampf(valor / maximo, 0.0, 1.0)
	if absf(_suave - alvo) > 0.002:
		_suave = move_toward(_suave, alvo, delta * 1.6)
		queue_redraw()
	else:
		_suave = alvo


func _draw() -> void:
	var mold := PainelDourado
	var x := recuo_icone
	var y := 4.0

	# ---- medalhão do ícone, no mesmo ouro dos menus
	if icone != null:
		var cx := Rect2(0.0, y - 3.0, 22.0, 22.0)
		mold.quadro(self, cx, 0.0, mold.OURO_ESC, 5.0)
		mold.quadro(self, cx, 1.0, mold.OURO, 5.0)
		mold.quadro(self, cx, 2.5, Color(0.062, 0.082, 0.160), 5.0)
		draw_texture_rect(icone, Rect2(1.0, y - 2.0, 20.0, 20.0), false)

	# ---- trilho: fio de ouro por fora, noite por dentro
	var tr := Rect2(x, y, larg_trilho, alt_trilho)
	draw_rect(Rect2(x + 1.0, y + 2.0, larg_trilho, alt_trilho), Color(0, 0, 0, 0.42), true)
	mold.quadro(self, tr, 0.0, mold.OURO_ESC, 4.0)
	mold.quadro(self, tr, 1.0, mold.OURO, 4.0)
	mold.quadro(self, tr, 2.0, Color(0.047, 0.060, 0.115), 4.0)

	# ---- preenchimento
	var dentro := larg_trilho - 6.0
	var w := dentro * _suave
	if w > 0.0:
		draw_rect(Rect2(x + 3.0, y + 3.0, w, alt_trilho - 6.0), cor, true)
		draw_rect(Rect2(x + 3.0, y + 3.0, w, (alt_trilho - 6.0) * 0.44), cor_clara, true)
		draw_rect(Rect2(x + 3.0, y + 3.0, w, 1.0), Color(1, 1, 1, 0.30), true)
	for i in range(1, segmentos):
		var sx := x + 3.0 + dentro * (float(i) / float(segmentos))
		draw_line(Vector2(sx, y + 3.0), Vector2(sx, y + alt_trilho - 3.0),
			Color(0, 0, 0, 0.34), 1.0)

	if mostrar_numero:
		var txt := "%d/%d" % [int(round(valor)), int(round(maximo))]
		var fonte := ThemeDB.fallback_font
		var px := x + larg_trilho + 9.0
		draw_string_outline(fonte, Vector2(px, y + alt_trilho - 2.0), txt,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0.02, 0.03, 0.06, 0.92))
		draw_string(fonte, Vector2(px, y + alt_trilho - 2.0), txt,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.96, 0.92, 0.80))
