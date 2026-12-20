extends Node2D
##============================================================================
## EFEITO DE CURA  —  anéis brancos subindo do personagem, com faíscas.
##============================================================================

const DURACAO := 1.0

var _tempo: float = 0.0
var _raio_base: float = 30.0


func montar(raio: float = 30.0) -> void:
	_raio_base = raio
	var p := CPUParticles2D.new()
	p.texture = Dados.carregar_textura("ui/particula.png")
	p.amount = 26
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 0.25
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(raio * 0.7, 6.0)
	p.direction = Vector2(0, -1)
	p.spread = 22.0
	p.gravity = Vector2(0, -70)
	p.initial_velocity_min = 55.0
	p.initial_velocity_max = 115.0
	p.scale_amount_min = 0.22
	p.scale_amount_max = 0.55
	p.color = Color(0.80, 1.0, 0.86, 1.0)
	p.position = Vector2(0, 10)
	add_child(p)
	p.emitting = true
	# a animação de cura desenhada sobe junto com as faíscas
	var sp := Sprite2D.new()
	sp.texture = Dados.carregar_textura("efeitos/cura.png")
	sp.hframes = 6
	var esc := raio * 2.6 / float(sp.texture.get_height())
	sp.scale = Vector2(esc, esc)
	sp.position = Vector2(0, -raio * 0.4)
	add_child(sp)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: sp.frame = mini(5, int(v)), 0.0, 5.99, DURACAO * 0.95)
	set_process(true)


func _process(delta: float) -> void:
	_tempo += delta
	queue_redraw()
	if _tempo >= DURACAO:
		queue_free()


func _draw() -> void:
	# três anéis que sobem e abrem, defasados no tempo
	for i in range(3):
		var t := (_tempo - float(i) * 0.14) / 0.72
		if t <= 0.0 or t >= 1.0:
			continue
		var raio := _raio_base * (0.35 + t * 0.95)
		var alt := -t * 46.0 + 12.0
		var a := (1.0 - t) * 0.85
		draw_arc(Vector2(0, alt), raio, 0.0, TAU, 40, Color(0.86, 1.0, 0.90, a), 2.5, true)
		draw_arc(Vector2(0, alt), raio * 0.68, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, a * 0.55), 1.5, true)
