extends Control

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
## Peça de preenchimento do UI KIT (barra_vermelha, barra_azul...).
var preenchimento: String = "barra_vermelha"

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
	if caminho_icone.ends_with("ic_mana.png"):
		preenchimento = "barra_azul"
	elif caminho_icone.ends_with("ic_stamina.png"):
		preenchimento = "barra_verde"
	elif caminho_icone.ends_with("ic_xp.png"):
		preenchimento = "barra_dourada"
	alt_trilho = 18.0
	custom_minimum_size = Vector2(larg_trilho + recuo_icone + 96.0, 27.0)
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
	var x := recuo_icone
	var y := 4.0

	# ---- trilho: a moldura de barra do UI KIT
	var tr := Rect2(x, y - 2.0, larg_trilho, alt_trilho + 4.0)
	KitUI.desenhar(self, "barra_moldura", tr, 0.55)

	# ---- preenchimento: a tira colorida do kit, cortada no valor
	var dentro := Rect2(x + 7.0, y + 3.0, larg_trilho - 14.0, alt_trilho - 6.0)
	var w := dentro.size.x * _suave
	var t := KitUI.tex(preenchimento)
	if w > 0.5 and t != null:
		var tw := float(t.get_width())
		var th := float(t.get_height())
		# as pontas arredondadas ficam; o meio estica
		var ponta := minf(th * 0.5, w * 0.5)
		var pd := ponta * dentro.size.y / th
		pd = minf(pd, w * 0.5)
		draw_texture_rect_region(t, Rect2(dentro.position, Vector2(pd, dentro.size.y)),
			Rect2(0, 0, ponta, th))
		draw_texture_rect_region(t, Rect2(dentro.position + Vector2(pd, 0), Vector2(maxf(0.0, w - 2.0 * pd), dentro.size.y)),
			Rect2(ponta, 0, tw - 2.0 * ponta, th))
		draw_texture_rect_region(t, Rect2(dentro.position + Vector2(w - pd, 0), Vector2(pd, dentro.size.y)),
			Rect2(tw - ponta, 0, ponta, th))
	for i in range(1, segmentos):
		var sx := dentro.position.x + dentro.size.x * (float(i) / float(segmentos))
		draw_line(Vector2(sx, dentro.position.y + 1.0), Vector2(sx, dentro.end.y - 1.0),
			Color(0, 0, 0, 0.22), 1.0)

	# ---- medalhão redondo com o ícone, por cima da ponta da barra
	if icone != null:
		var cx := Rect2(0.0, y - 6.0, 30.0, 30.0)
		draw_texture_rect(KitUI.tex("slot_redondo"), cx, false)
		draw_texture_rect(icone, cx.grow(-5.0), false)

	if mostrar_numero:
		var txt := "%d/%d" % [int(round(valor)), int(round(maximo))]
		var fonte := ThemeDB.fallback_font
		var px := x + larg_trilho + 7.0
		draw_string_outline(fonte, Vector2(px, y + alt_trilho - 2.0), txt,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0.02, 0.03, 0.06, 0.92))
		draw_string(fonte, Vector2(px, y + alt_trilho - 2.0), txt,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.96, 0.92, 0.80))
