extends CharacterBody2D
##============================================================================
## MONSTRO NO MAPA
##============================================================================
## Regras de percepção:
##  - não enxerga pelas costas (cone à frente e aos lados)
##  - não enxerga ATRAVÉS de parede: há um raio de visão de verdade
##  - desiste rápido se você abrir distância, e cansa se correr demais
##  - não entra na sua casa: lá ele fica com raiva e volta
## Se por algum motivo ele travar, some sozinho e renasce depois.
##============================================================================

signal encostou(monstro)
signal sumiu(monstro)

const RAIO_PERCEPCAO := 104.0
## Quanto a velocidade do monstro muda por segundo: sem liga-desliga.
const ACEL_MONSTRO := 900.0
const ANGULO_VISAO := 105.0
const RAIO_OUVIDO := 34.0
const RAIO_DESISTIR := 190.0      # passou disso, começa a perder você
const TEMPO_DESISTIR := 1.1       # e desiste rápido
const DIST_TOQUE := 26.0

const FOLEGO_MAX := 100.0
const FOLEGO_GASTO := 17.0
const FOLEGO_GANHO := 13.0

const TEMPO_TRAVADO := 6.0        # perseguindo sem sair do lugar = travou

var id_monstro: String = "rato"
var origem: Vector2 = Vector2.ZERO
var jogador = null
var mapa = null
var ativo: bool = true
var congelado: bool = false
var dormindo: bool = false     # preso e quieto: não anda nem começa luta sozinho
var desperto: bool = false     # acordou porque falaram com ele

var estado: String = "passeando"
var folego: float = FOLEGO_MAX

var _destino: Vector2 = Vector2.ZERO
var _espera: float = 0.0
var _troca_destino: float = 0.0
var _fora_de_alcance: float = 0.0
var _velocidade: float = 34.0
var _alvo_vel: Vector2 = Vector2.ZERO
var _olhando: Vector2 = Vector2.DOWN
var _anim: float = 0.0
var _parado_ha: float = 0.0
var _ultima_pos: Vector2 = Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite2D
@onready var alerta: Sprite2D = $Alerta


func configurar(id: String, pos: Vector2) -> void:
	id_monstro = id
	origem = pos
	global_position = pos
	_destino = pos
	_ultima_pos = pos
	# mais devagar que antes: dá para despistar de verdade
	_velocidade = 20.0 + float(Dados.MONSTROS[id]["vel"]) * 1.25


func _ready() -> void:
	var caminho: String = str(Dados.MONSTROS[id_monstro]["sprite"])
	Anim4D.preparar(sprite, caminho)
	alerta.visible = false
	# o balão fica logo acima da cabeça, seja um rato ou um dragão
	var alt_quadro: float = float(sprite.texture.get_height()) / 4.0
	alerta.position = Vector2(0, -alt_quadro * 0.5 - 8.0)
	_anim = randf() * 6.0


func _physics_process(delta: float) -> void:
	if dormindo:
		velocity = Vector2.ZERO
		_dormir(delta)
		return
	if not ativo or jogador == null or congelado:
		_alvo_vel = Vector2.ZERO
		velocity = velocity.move_toward(_alvo_vel, ACEL_MONSTRO * delta * 2.0)
		move_and_slide()
		return

	var para_jogador: Vector2 = jogador.global_position - global_position
	var dist := para_jogador.length()

	if dist <= DIST_TOQUE:
		ativo = false
		alerta.visible = false
		encostou.emit(self)
		return

	match estado:
		"passeando", "voltando":
			folego = minf(FOLEGO_MAX, folego + FOLEGO_GANHO * delta)
			if _percebe(para_jogador, dist):
				_alertar()
			else:
				_passear(delta)
		"alerta":
			_alvo_vel = Vector2.ZERO
			_espera -= delta
			if _espera <= 0.0:
				estado = "perseguindo"
		"perseguindo":
			_perseguir(delta, para_jogador, dist)

	_animar(delta)
	velocity = velocity.move_toward(_alvo_vel, ACEL_MONSTRO * delta)
	move_and_slide()
	_checar_travamento(delta)


# ------------------------------------------------------------- DORMINDO
## O preso dorme deitado (folha "..._dormindo", respirando) e só se levanta
## quando falam com ele. Se o jogador se afasta, volta a deitar.
func acordar() -> void:
	desperto = true


func _dormir(delta: float) -> void:
	if desperto and jogador != null \
			and global_position.distance_to(jogador.global_position) > 170.0:
		desperto = false
	var folha := "monstros/dragao_acorrentado.png" if desperto else "monstros/dragao_dormindo.png"
	sprite.texture = Dados.carregar_textura(folha)
	_anim += delta
	sprite.frame_coords = Vector2i(0 if desperto else int(_anim / 1.1) % 2, Anim4D.BAIXO)


# ------------------------------------------------------------- PERCEPÇÃO
func _percebe(para_jogador: Vector2, dist: float) -> bool:
	if _em_zona_segura():
		return false
	if dist > RAIO_PERCEPCAO:
		return false
	if not _tem_linha_de_visao():
		return false
	if dist <= RAIO_OUVIDO:
		return true
	var ang := rad_to_deg(_olhando.angle_to(para_jogador.normalized()))
	return absf(ang) <= ANGULO_VISAO


## Dispara um raio até o jogador. Se bater em parede antes, não te viu.
func _tem_linha_de_visao() -> bool:
	var espaco := get_world_2d().direct_space_state
	var consulta := PhysicsRayQueryParameters2D.create(
		global_position, jogador.global_position, 1)
	consulta.exclude = [self]
	var batida := espaco.intersect_ray(consulta)
	return batida.is_empty()


## A casa é abrigo: dentro dela nenhum monstro te alcança.
func _em_zona_segura() -> bool:
	if mapa == null or jogador == null:
		return false
	var t: Vector2i = mapa.tile_em(jogador.global_position)
	var ch: String = mapa.letra(t.x, t.y)
	return ch == "h" or ch == "D" or ch == "C"


# -------------------------------------------------------------- ESTADOS
func _alertar() -> void:
	estado = "alerta"
	_espera = 0.4
	_fora_de_alcance = 0.0
	_alvo_vel = Vector2.ZERO
	_mostrar_marca("ui/exclamacao.png")


func _perseguir(delta: float, para_jogador: Vector2, dist: float) -> void:
	if _em_zona_segura():
		_desistir(true)
		return
	if dist > RAIO_DESISTIR or not _tem_linha_de_visao():
		_fora_de_alcance += delta
		if _fora_de_alcance >= TEMPO_DESISTIR:
			_desistir(false)
			return
	else:
		_fora_de_alcance = 0.0

	# cansaço: corre, cansa, e aí só anda
	var cansado := folego <= 1.0
	if cansado:
		folego = minf(FOLEGO_MAX, folego + FOLEGO_GANHO * delta)
		if folego >= FOLEGO_MAX * 0.45:
			cansado = false
	else:
		folego = maxf(0.0, folego - FOLEGO_GASTO * delta)

	var fator := 0.62 if folego <= 1.0 else 1.25
	_alvo_vel = para_jogador.normalized() * (_velocidade * fator)
	_olhando = para_jogador.normalized()


func _desistir(com_raiva: bool) -> void:
	estado = "voltando"
	_destino = origem
	_espera = 0.0
	_troca_destino = 5.0
	_fora_de_alcance = 0.0
	if com_raiva:
		_mostrar_marca("ui/raiva.png")
		await get_tree().create_timer(1.1).timeout
	_esconder_marca()


func _mostrar_marca(caminho: String) -> void:
	alerta.texture = Dados.carregar_textura(caminho)
	alerta.visible = true
	alerta.modulate.a = 1.0
	alerta.scale = Vector2(0.2, 0.2)
	var tw := create_tween()
	tw.tween_property(alerta, "scale", Vector2(0.62, 0.62), 0.13) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(alerta, "scale", Vector2(0.5, 0.5), 0.09)


func _esconder_marca() -> void:
	if not is_instance_valid(alerta) or not alerta.visible:
		return
	var tw := create_tween()
	tw.tween_property(alerta, "modulate:a", 0.0, 0.28)
	tw.tween_callback(func(): alerta.visible = false)


func _passear(delta: float) -> void:
	_espera -= delta
	_troca_destino -= delta
	if _espera > 0.0:
		_alvo_vel = Vector2.ZERO
		return
	var chegou := global_position.distance_to(_destino) < 10.0
	if chegou or _troca_destino <= 0.0:
		if estado == "voltando" and chegou:
			estado = "passeando"
		_espera = randf_range(0.9, 2.4)
		_troca_destino = randf_range(2.5, 4.5)
		_destino = _sortear_destino()
		return
	var dir := (_destino - global_position).normalized()
	_alvo_vel = dir * _velocidade
	if dir.length() > 0.1:
		_olhando = dir


func _sortear_destino() -> Vector2:
	if mapa == null:
		return origem
	for _t in range(10):
		var p: Vector2 = origem + Vector2(randf_range(-80.0, 80.0), randf_range(-80.0, 80.0))
		var t: Vector2i = mapa.tile_em(p)
		if not mapa.solido(t.x, t.y):
			return mapa.centro_do_tile(t)
	return origem


## Se ficar preso perseguindo sem andar, some e deixa o mundo renascê-lo.
## Antes ele ficava parado no mapa para sempre, sem colisão e sem ação.
func _checar_travamento(delta: float) -> void:
	if estado != "perseguindo":
		_parado_ha = 0.0
		_ultima_pos = global_position
		return
	if global_position.distance_to(_ultima_pos) > 3.0:
		_parado_ha = 0.0
		_ultima_pos = global_position
		return
	_parado_ha += delta
	if _parado_ha >= TEMPO_TRAVADO:
		ativo = false
		sumiu.emit(self)


func _animar(delta: float) -> void:
	var v := velocity.length()
	if v > 2.0:
		_olhando = velocity.normalized()
		# correndo atrás de você usa o passo de corrida
		var correndo := estado == "perseguindo" and v > _velocidade * 0.9
		_anim += delta * (9.0 if correndo else 5.5) * clampf(v / maxf(_velocidade, 1.0), 0.5, 1.3)
		Anim4D.aplicar(sprite, _olhando, _anim, 2 if correndo else 1)
		sprite.scale = sprite.scale.lerp(Vector2.ONE, 0.3)
	else:
		Anim4D.aplicar(sprite, _olhando, 0.0, 0)
		sprite.scale = Vector2.ONE
