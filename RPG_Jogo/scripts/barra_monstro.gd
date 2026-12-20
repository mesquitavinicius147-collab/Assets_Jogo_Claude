extends Node2D
##============================================================================
## BARRA DE VIDA SOBRE O MONSTRO
##============================================================================
## Monstro comum: barra vermelha com borda branca e os números dentro.
## Chefe: barra maior, moldura dourada, caveira e marcas de divisão.
##============================================================================

var vida: int = 1
var vida_max: int = 1
var chefe: bool = false
var nome_monstro: String = ""
var _mostrado: float = 1.0          # valor suavizado, para a barra descer animada
var _caveira: Texture2D = null


func montar(n: String, vmax: int, e_chefe: bool) -> void:
	nome_monstro = n
	vida_max = maxi(1, vmax)
	vida = vida_max
	chefe = e_chefe
	_mostrado = 1.0
	if chefe:
		_caveira = Dados.carregar_textura("ui/caveira.png")
	set_process(true)


func atualizar(v: int) -> void:
	vida = clampi(v, 0, vida_max)


func _process(delta: float) -> void:
	var alvo := float(vida) / float(vida_max)
	if absf(_mostrado - alvo) > 0.001:
		_mostrado = move_toward(_mostrado, alvo, delta * 0.9)
		queue_redraw()


func _draw() -> void:
	if chefe:
		_desenhar_chefe()
	else:
		_desenhar_comum()


func _desenhar_comum() -> void:
	var larg := 76.0
	var alt := 11.0
	var x := -larg * 0.5
	var y := 0.0
	var bronze := Color(0.62, 0.48, 0.24)
	# sombra, moldura escura e fio de bronze
	draw_rect(Rect2(x - 3, y - 3, larg + 6, alt + 6), Color(0.03, 0.03, 0.05, 0.70), true)
	draw_rect(Rect2(x - 2, y - 2, larg + 4, alt + 4), Color(0.09, 0.10, 0.15), true)
	draw_rect(Rect2(x - 2, y - 2, larg + 4, alt + 4), bronze, false, 1.0)
	# trilho e preenchimento
	draw_rect(Rect2(x, y, larg, alt), Color(0.17, 0.05, 0.07), true)
	var w := larg * _mostrado
	if w > 0.0:
		draw_rect(Rect2(x, y, w, alt), Color(0.78, 0.14, 0.17), true)
		draw_rect(Rect2(x, y, w, alt * 0.45), Color(1.0, 0.42, 0.36, 0.52), true)
		draw_rect(Rect2(x, y, w, 1.0), Color(1.0, 0.70, 0.62, 0.55), true)
	# marcas de quarto, para dar leitura rápida do quanto falta
	for i in range(1, 4):
		var dx := x + larg * (float(i) / 4.0)
		draw_line(Vector2(dx, y + 1), Vector2(dx, y + alt - 1), Color(0, 0, 0, 0.38), 1.0)
	var txt := "%d/%d" % [vida, vida_max]
	var fonte := ThemeDB.fallback_font
	var tam := 9
	var lt := fonte.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	draw_string_outline(fonte, Vector2(-lt * 0.5, y + alt - 2.0), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 3, Color(0, 0, 0, 0.92))
	draw_string(fonte, Vector2(-lt * 0.5, y + alt - 2.0), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(1, 0.96, 0.94))


func _desenhar_chefe() -> void:
	var larg := 230.0
	var alt := 22.0
	var x := -larg * 0.5
	var y := 0.0
	var ouro := Color(0.86, 0.72, 0.30)
	var ouro_claro := Color(1.0, 0.90, 0.56)
	# sombra e moldura
	draw_rect(Rect2(x - 5, y - 5, larg + 10, alt + 10), Color(0.05, 0.04, 0.03, 0.72), true)
	draw_rect(Rect2(x - 4, y - 4, larg + 8, alt + 8), ouro, false, 2.0)
	draw_rect(Rect2(x - 2, y - 2, larg + 4, alt + 4), ouro_claro, false, 1.0)
	# trilho e preenchimento
	draw_rect(Rect2(x, y, larg, alt), Color(0.18, 0.04, 0.06), true)
	var w := larg * _mostrado
	if w > 0.0:
		draw_rect(Rect2(x, y, w, alt), Color(0.74, 0.10, 0.14), true)
		draw_rect(Rect2(x, y, w, alt * 0.40), Color(1.0, 0.36, 0.32, 0.5), true)
	# divisões de quarto
	for i in range(1, 4):
		var dx := x + larg * (float(i) / 4.0)
		draw_line(Vector2(dx, y + 2), Vector2(dx, y + alt - 2), Color(0, 0, 0, 0.45), 1.0)
	# ornamentos nas pontas
	for lado in [-1.0, 1.0]:
		var px := x + (larg + 8) * (0.0 if lado < 0.0 else 1.0) - (4.0 if lado < 0.0 else -4.0)
		draw_circle(Vector2(px, y + alt * 0.5), 4.5, ouro)
		draw_circle(Vector2(px, y + alt * 0.5), 2.0, Color(0.35, 0.26, 0.08))
	if _caveira != null:
		draw_texture_rect(_caveira, Rect2(-11, y - 54, 22, 22), false)
	var fonte := ThemeDB.fallback_font
	var nome_txt := nome_monstro.to_upper()
	var ln := fonte.get_string_size(nome_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	draw_string_outline(fonte, Vector2(-ln * 0.5, y - 9), nome_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.9))
	draw_string(fonte, Vector2(-ln * 0.5, y - 9), nome_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ouro_claro)
	var txt := "%d/%d" % [vida, vida_max]
	var lt := fonte.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	draw_string_outline(fonte, Vector2(-lt * 0.5, y + alt - 6), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.9))
	draw_string(fonte, Vector2(-lt * 0.5, y + alt - 6), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1))
