extends Node2D
##============================================================================
## EFEITOS DE COMBATE  —  corte de espada e magias.
##============================================================================
## Tudo é desenhado por código em cima do alvo: nenhuma imagem extra, e o
## efeito acompanha o tamanho do sprite. Cada tipo tem a sua própria forma.
##============================================================================

const DURACOES := {
	"corte": 0.46, "trovao": 0.52, "gelo": 0.60, "fogo": 0.62, "arcano": 0.50,
}

var tipo: String = "corte"
var raio: float = 46.0
var _t: float = 0.0
var _dur: float = 0.4
var _semente: float = 0.0


func montar(qual: String, tamanho: float = 46.0) -> void:
	tipo = qual
	raio = tamanho
	_dur = float(DURACOES.get(qual, 0.45))
	_semente = randf() * 10.0
	_particulas()
	_animacao()
	set_process(true)


## A animação desenhada (folha de 6 quadros do Gemini, em efeitos/).
const FOLHAS := {
	"corte": "efeitos/corte.png", "trovao": "efeitos/raio.png",
	"gelo": "efeitos/congelar.png", "fogo": "efeitos/explosao_fogo.png",
	"arcano": "efeitos/sombra.png", "impacto": "efeitos/impacto.png",
	"critico": "efeitos/critico.png", "cura": "efeitos/cura.png",
}
var _anim_sp: Sprite2D = null


func _animacao() -> void:
	var caminho: String = str(FOLHAS.get(tipo, ""))
	if caminho == "":
		return
	_anim_sp = Sprite2D.new()
	_anim_sp.texture = Dados.carregar_textura(caminho)
	_anim_sp.hframes = 6
	var lado := float(_anim_sp.texture.get_height())
	var esc := raio * 2.3 / lado
	_anim_sp.scale = Vector2(esc, esc)
	add_child(_anim_sp)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: _anim_sp.frame = mini(5, int(v)),
		0.0, 5.99, _dur * 1.35)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= _dur * 1.4:
		set_process(false)
		# espera as partículas acabarem antes de sumir
		await get_tree().create_timer(0.7).timeout
		queue_free()


func _p() -> float:
	return clampf(_t / _dur, 0.0, 1.0)


# ------------------------------------------------------------- PARTÍCULAS
func _particulas() -> void:
	var cfg := {
		"corte":  {"cor": Color(1, 1, 1, 0.9),        "n": 14, "v": 180.0, "g": 240.0},
		"trovao": {"cor": Color(1.0, 0.95, 0.55, 1.0), "n": 22, "v": 220.0, "g": 60.0},
		"gelo":   {"cor": Color(0.70, 0.92, 1.0, 1.0), "n": 24, "v": 140.0, "g": 180.0},
		"fogo":   {"cor": Color(1.0, 0.62, 0.22, 1.0), "n": 30, "v": 170.0, "g": -140.0},
		"arcano": {"cor": Color(0.80, 0.62, 1.0, 1.0), "n": 20, "v": 150.0, "g": -60.0},
	}
	var c: Dictionary = cfg.get(tipo, cfg["corte"])
	var p := CPUParticles2D.new()
	p.texture = Dados.carregar_textura("ui/particula.png")
	p.amount = int(c["n"])
	p.lifetime = 0.6
	p.one_shot = true
	p.explosiveness = 0.92
	p.spread = 180.0
	p.gravity = Vector2(0, float(c["g"]))
	p.initial_velocity_min = float(c["v"]) * 0.45
	p.initial_velocity_max = float(c["v"])
	p.scale_amount_min = 0.2
	p.scale_amount_max = 0.55
	p.color = c["cor"]
	add_child(p)
	p.emitting = true


# ---------------------------------------------------------------- DESENHO
func _draw() -> void:
	if _anim_sp != null:
		return
	match tipo:
		"corte": _corte()
		"trovao": _trovao()
		"gelo": _gelo()
		"fogo": _fogo()
		"arcano": _arcano()


## Uma lâmina única: a ponta dispara de um canto ao outro e a base vem
## atrás, como bastão retrátil. Nada de dois riscos cruzados.
func _corte() -> void:
	var t := _p()
	var ang := deg_to_rad(-56.0 + _semente * 24.0)
	var dir := Vector2(cos(ang), sin(ang))
	var meio := raio * 1.22
	var ini := -dir * meio
	var fim := dir * meio

	# a ponta sai rápido e desacelera; a base só começa depois
	var ponta := clampf(t / 0.34, 0.0, 1.0)
	ponta = 1.0 - pow(1.0 - ponta, 3.0)
	var base := clampf((t - 0.44) / 0.56, 0.0, 1.0)
	base = base * base

	var p1 := ini.lerp(fim, base)
	var p2 := ini.lerp(fim, ponta)
	if p1.distance_to(p2) < 1.0:
		return
	var a := (1.0 - pow(base, 1.3)) * 0.95

	draw_line(p1, p2, Color(0.72, 0.86, 1.0, a * 0.20), 16.0)
	draw_line(p1, p2, Color(1.0, 0.99, 0.94, a * 0.42), 7.0)
	draw_line(p1, p2, Color(1, 1, 1, a), 2.5)

	# brilho na ponta enquanto ela ainda avança
	if ponta < 1.0:
		draw_circle(p2, 3.0 + 7.0 * (1.0 - ponta), Color(1, 1, 1, a * 0.75))


## Raio que cai de cima, com clarão.
func _trovao() -> void:
	var t := _p()
	var a := 1.0 - t
	var alto := -raio * 4.2
	var pontos := PackedVector2Array()
	var n := 9
	for i in range(n + 1):
		var f := float(i) / float(n)
		var y := alto + (0.0 - alto) * f
		var desvio := 0.0 if i == 0 or i == n else sin(_semente + f * 14.0) * raio * 0.45
		pontos.append(Vector2(desvio, y))
	if t < 0.55:
		draw_polyline(pontos, Color(1, 1, 0.75, a * 0.35), 13.0)
		draw_polyline(pontos, Color(1, 1, 0.92, a), 4.0)
	draw_circle(Vector2.ZERO, raio * (0.4 + t * 1.5), Color(1, 0.96, 0.6, a * 0.35))
	draw_arc(Vector2.ZERO, raio * (0.5 + t * 1.4), 0.0, TAU, 32, Color(1, 0.94, 0.5, a * 0.8), 3.0, true)


## Lascas que fecham sobre o alvo e um anel de gelo.
func _gelo() -> void:
	var t := _p()
	var a := 1.0 - t
	var fecha := 1.0 - clampf(t * 1.7, 0.0, 1.0)
	for i in range(7):
		var ang := _semente + float(i) * TAU / 7.0
		var dir := Vector2(cos(ang), sin(ang))
		var centro := dir * (raio * (0.45 + fecha * 1.5))
		var lado := dir.orthogonal() * raio * 0.17
		var ponta := centro - dir * raio * 0.42
		draw_colored_polygon(PackedVector2Array([ponta, centro + lado, centro - lado]),
			Color(0.72, 0.92, 1.0, a))
		draw_polyline(PackedVector2Array([ponta, centro + lado, centro - lado, ponta]),
			Color(1, 1, 1, a * 0.9), 1.5)
	draw_arc(Vector2.ZERO, raio * (0.35 + t * 1.0), 0.0, TAU, 36, Color(0.78, 0.94, 1.0, a * 0.8), 3.0, true)


## Bola que cresce e abre em labaredas.
func _fogo() -> void:
	var t := _p()
	var a := 1.0 - t
	var r := raio * (0.25 + t * 1.65)
	draw_circle(Vector2.ZERO, r, Color(1.0, 0.42, 0.12, a * 0.35))
	draw_circle(Vector2.ZERO, r * 0.68, Color(1.0, 0.66, 0.20, a * 0.6))
	draw_circle(Vector2.ZERO, r * 0.34, Color(1.0, 0.92, 0.62, a * 0.9))
	for i in range(9):
		var ang := _semente * 0.6 + float(i) * TAU / 9.0
		var dir := Vector2(cos(ang), sin(ang))
		var base := dir * r * 0.75
		var alturas := raio * (0.35 + 0.5 * sin(_semente + float(i) * 2.1 + t * 7.0))
		var lado := dir.orthogonal() * raio * 0.18
		draw_colored_polygon(PackedVector2Array([base + lado, base - lado, base + dir * alturas]),
			Color(1.0, 0.55 + 0.3 * a, 0.18, a * 0.85))


## Anéis roxos girando, para magia genérica.
func _arcano() -> void:
	var t := _p()
	var a := 1.0 - t
	for i in range(3):
		var r := raio * (0.3 + t * 1.3) * (1.0 - float(i) * 0.22)
		var giro := _semente + t * 6.0 + float(i)
		var pontos := PackedVector2Array()
		for k in range(7):
			var ang := giro + float(k) * TAU / 6.0
			pontos.append(Vector2(cos(ang), sin(ang)) * r)
		draw_polyline(pontos, Color(0.78, 0.58, 1.0, a * 0.9), 2.5)
	draw_circle(Vector2.ZERO, raio * 0.3 * (1.0 - t), Color(0.92, 0.82, 1.0, a))
