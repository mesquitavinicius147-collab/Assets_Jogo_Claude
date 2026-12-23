@tool
extends RefCounted
##============================================================================
## MONTANHA NATURAL: em vez de blocos quadrados, o contorno dos "#" vira uma
## linha curva e irregular e a montanha é assentada PEDRA POR PEDRA sobre ela.
## Tudo é sorteado pela posição, então sai sempre igual.
##============================================================================
const Pedras = preload("res://scripts/montanha_pedras.gd")
const T := 32.0
const ALTURA := 84.0          # altura média do paredão, em pixels
const LUZ := 0.95              # a MESMA para todas as pedras (decisão do Samuel)
const FORA := 4               # blocos "fantasma" além da beirada do mapa

var tela: CanvasItem
var caverna := false           # sem capim; em cima da rocha é escuridão
var reto_desde := INF          # câmara do chefe: parede de blocos, linha reta
const ESCURO := Color8(17, 15, 21)
static var atlas: Texture2D       # vive enquanto o desenho estiver na tela
var largura := 0
var altura := 0
var blocos := {}
var calmos: Array = []        # entradas: ali o pé da montanha fica reto
var _ruido := FastNoiseLite.new()


func desenhar(alvo: CanvasItem, grade: Array, larg: int,
		alt: int, entradas: Array) -> void:
	tela = alvo
	atlas = load("res://assets/sprites/mapa/monte_pedras_atlas.png")
	largura = larg
	altura = alt
	calmos = entradas
	_ruido.seed = 11
	_ruido.frequency = 1.0
	for y in range(-FORA, alt + FORA):
		for x in range(-FORA, larg + FORA):
			if str(grade[clampi(y, 0, alt - 1)][clampi(x, 0, larg - 1)]) == "#":
				blocos[Vector2i(x, y)] = true
	if blocos.is_empty():
		return
	var contornos: Array = []
	for laco in _lacos():
		contornos.append(_natural(laco))
	var colunas := _colunas(contornos)
	if caverna:
		_escuridao(colunas)
	_paredao(colunas)
	_beiradas(contornos, colunas)
	_crista(colunas)
	_pe_da_montanha(colunas)


## Dentro da terra não há grama em cima da rocha: é breu.
func _escuridao(col: Dictionary) -> void:
	for gx: int in col:
		if float(gx) >= reto_desde:
			continue      # a sala do chefe é pintada reta, pelo mapa
		for f: Vector3 in col[gx]:
			var r := Rect2(gx, f.z, 2, f.x - f.z + 1.0).intersection(
					Rect2(0, 0, largura * T, altura * T))
			if r.has_area():
				tela.draw_rect(r, ESCURO)


## ---- contorno -----------------------------------------------------------
func _lacos() -> Array:
	var prox := {}
	for c: Vector2i in blocos:
		for lado in [[Vector2i(0, -1), Vector2i(0, 0), Vector2i(1, 0)],
				[Vector2i(1, 0), Vector2i(1, 0), Vector2i(1, 1)],
				[Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 1)],
				[Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, 0)]]:
			var v: Vector2i = c + lado[0]
			if blocos.has(v):
				continue
			var a: Vector2i = c + lado[1]
			if not prox.has(a):
				prox[a] = []
			prox[a].append(c + lado[2])
	var lacos: Array = []
	while not prox.is_empty():
		var ini: Vector2i = prox.keys()[0]
		var atual := ini
		var laco := PackedVector2Array()
		while prox.has(atual):
			laco.append(Vector2(atual) * T)
			var saidas: Array = prox[atual]
			var seg: Vector2i = saidas.pop_back()
			if saidas.is_empty():
				prox.erase(atual)
			atual = seg
		if laco.size() > 2:
			lacos.append(laco)
	return lacos


## Arredonda os degraus e entorta a linha, como rocha de verdade.
func _natural(laco: PackedVector2Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in laco.size():
		var a := laco[i]
		var b := laco[(i + 1) % laco.size()]
		var n := maxi(1, roundi(a.distance_to(b) / 4.0))
		for k in n:
			pts.append(a.lerp(b, float(k) / n))
	var total := pts.size()
	for passada in 2:
		var novo := PackedVector2Array()
		for i in total:
			var soma := Vector2.ZERO
			for k in range(-7, 8):
				soma += pts[posmod(i + k, total)]
			novo.append(soma / 15.0)
		pts = novo
	var saida := PackedVector2Array()
	for i in total:
		var p := pts[i]
		var t := (pts[(i + 1) % total] - pts[posmod(i - 1, total)]).normalized()
		var fora := Vector2(t.y, -t.x)
		var d := _ruido.get_noise_2d(p.x / 75.0, p.y / 75.0) * 26.0 \
				+ _ruido.get_noise_2d(p.x / 24.0 + 31.0, p.y / 24.0) * 9.0
		saida.append(p + fora * d * _calma(p))
	return saida


func _calma(p: Vector2) -> float:
	var k := 1.0
	if caverna:            # dentro, a rocha entorta um pouco menos
		k = 0.7 * clampf((reto_desde - p.x) / 96.0, 0.0, 1.0)
	for e: Vector2 in calmos:
		var d := Vector2((p.x - e.x) / 1.0, (p.y - e.y) / 1.6).length()
		k = minf(k, clampf((d - 52.0) / 60.0, 0.0, 1.0))
	return k


## ---- paredão: para cada faixa vertical, onde começa e termina ----------
func _colunas(contornos: Array) -> Dictionary:
	var col := {}
	for gx in range(-64, int(largura * T) + 64, 2):
		var x := float(gx) + 0.37
		var ys: Array = []
		for c: PackedVector2Array in contornos:
			for i in c.size():
				var a := c[i]
				var b := c[(i + 1) % c.size()]
				if (a.x <= x) != (b.x <= x):
					ys.append(a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x))
		ys.sort()
		var faixas: Array = []
		for i in range(0, ys.size() - 1, 2):
			var pe: float = ys[i + 1]
			var h := ALTURA + _ruido.get_noise_2d(x / 55.0, 7.0) * 30.0 * _calma(Vector2(x, pe))
			faixas.append(Vector3(maxf(ys[i], pe - h), pe, ys[i]))   # crista, pé, fundo
		if not faixas.is_empty():
			col[gx] = faixas
	return col


func _faixa(col: Dictionary, x: float, y: float) -> Vector3:
	var gx := int(floor(x / 2.0)) * 2
	for f: Vector3 in col.get(gx, []):
		if y >= f.x and y <= f.y:
			return f
	return Vector3.INF


func _sorte(a: float, b: float, s: int) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233 + s * 37.719) * 43758.5453, 1.0)


## Uma pedra do atlas (arte 2x: sai com metade do tamanho).
func _pedra(lista: Array, centro: Vector2, escala: float, luz: float, chave: int) -> void:
	var r: Rect2 = lista[int(_sorte(centro.x, centro.y, chave) * lista.size()) % lista.size()]
	var tam := r.size * 0.5 * escala
	var destino := Rect2((centro - tam * 0.5).round(), tam.round())
	# nada passa da beirada do mapa: o que sobraria fora é cortado
	var dentro := destino.intersection(Rect2(0, 0, largura * T, altura * T))
	if not dentro.has_area():
		return
	var fator := r.size / destino.size
	var fonte := Rect2(r.position + (dentro.position - destino.position) * fator,
			dentro.size * fator)
	tela.draw_texture_rect_region(atlas, dentro, fonte, Color.WHITE if caverna else Color(luz, luz * 0.975, luz * 0.92))


func _paredao(col: Dictionary) -> void:
	for gx: int in col:
		if float(gx) >= reto_desde:
			continue
		for f: Vector3 in col[gx]:
			var faixa := Rect2(gx, f.x, 2, f.y - f.x).intersection(
					Rect2(0, 0, largura * T, altura * T))
			if faixa.has_area():
				tela.draw_rect(faixa, Color8(56, 50, 62))
	var pedras: Array = []
	var x := -48.0
	var i := 0
	while x < largura * T + 48.0:
		for f: Vector3 in col.get(int(floor(x / 2.0)) * 2, []):
			if x >= reto_desde:
				break
			var y := f.x + 5.0 + (i % 2) * 6.0
			while y < f.y - 4.0:
				var p := Vector2(x + _sorte(x, y, 1) * 6.0 - 3.0, y + _sorte(x, y, 2) * 6.0 - 3.0)
				pedras.append([p])
				y += 9.5
		x += 8.0
		i += 1
	pedras.sort_custom(func(a, b): return a[0].y < b[0].y)
	for item in pedras:
		var p: Vector2 = item[0]
		_pedra(Pedras.FACE, p, 0.8 + _sorte(p.x, p.y, 3) * 0.38, LUZ, 4)


## ---- anda por uma linha em passos iguais --------------------------------
func _passos(pts: PackedVector2Array, passo: float, fechado: bool) -> Array:
	var saida: Array = []
	var resto := 0.0
	var n := pts.size() if fechado else pts.size() - 1
	for i in n:
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var d := a.distance_to(b)
		while resto < d:
			var t := (b - a) / d
			saida.append([a + t * resto, Vector2(t.y, -t.x)])   # ponto, lado de fora
			resto += passo
		resto -= d
	return saida


## Borda de pedras nos lados e no fundo do planalto (e o capim por cima).
func _beiradas(contornos: Array, col: Dictionary) -> void:
	for c: PackedVector2Array in contornos:
		for item in _passos(c, 7.0, true):
			var p: Vector2 = item[0]
			var fora: Vector2 = item[1]
			if fora.y > 0.55 or p.x >= reto_desde:
				continue                       # isso é pé de paredão
			var dentro := p - fora * 5.0
			if _faixa(col, dentro.x, dentro.y) != Vector3.INF \
					and _faixa(col, dentro.x, dentro.y + 14.0) != Vector3.INF:
				continue                       # o paredão já cobre
			_pedra(Pedras.FACE, p - fora * 7.0 + Vector2(0, 2), 0.6 + _sorte(p.x, p.y, 5) * 0.35,
					LUZ, 6)
			_pedra(Pedras.TOPO, p - fora * 2.0, 0.6 + _sorte(p.x, p.y, 7) * 0.38, LUZ, 8)
			_capim(p - fora * 12.0, 2)
			if fora.y > -0.3 and _sorte(p.x, p.y, 9) < 0.3:
				_capim(p + fora * 5.0, 3)


## A quina entre a grama de cima e o paredão.
func _crista(col: Dictionary) -> void:
	var chaves := col.keys()
	chaves.sort()
	var linhas: Array = []
	var abertas: Array = []
	for gx: int in chaves:
		var novas: Array = []
		for f: Vector3 in col[gx]:
			if f.x - f.z < 3.0:
				continue                       # sem planalto em cima: já tem borda
			if float(gx) >= reto_desde:
				continue
			var p := Vector2(gx, f.x)
			var achou := -1
			for k in abertas.size():
				var u: Vector2 = abertas[k][-1]
				if u.x == gx - 2 and absf(u.y - p.y) < 40.0:
					achou = k
					break
			if achou >= 0:
				var l: PackedVector2Array = abertas[achou]
				l.append(p)
				novas.append(l)
				abertas.remove_at(achou)
			else:
				novas.append(PackedVector2Array([p]))
		linhas.append_array(abertas)
		abertas = novas
	linhas.append_array(abertas)
	for l: PackedVector2Array in linhas:
		if l.size() < 2:
			continue
		for item in _passos(l, 8.0, false):
			var p: Vector2 = item[0]
			p.y += _sorte(p.x, p.y, 10) * 4.0 - 2.0
			_pedra(Pedras.TOPO, p + Vector2(0, 3), 0.62 + _sorte(p.x, p.y, 11) * 0.4,
					LUZ, 13)
			_capim(p + Vector2(0, -3), 3)
			if _sorte(p.x, p.y, 23) < 0.14:     # tufo que escorre pela pedra
				_capim(p + Vector2(0, 7), 4)


## Pedras caídas e capim no pé, para a rocha nascer do chão.
func _pe_da_montanha(col: Dictionary) -> void:
	var x := -40.0
	while x < largura * T + 40.0:
		for f: Vector3 in col.get(int(floor(x / 2.0)) * 2, []):
			var p := Vector2(x, f.y)
			var k := _calma(p)
			if p.x >= reto_desde:
				continue
			if caverna:
				k = 1.0
			if k > 0.5 and _sorte(x, f.y, 14) < 0.55:
				_pedra(Pedras.SOLTA, p + Vector2(0, -2 + _sorte(x, f.y, 15) * 5.0),
						0.6 + _sorte(x, f.y, 16) * 0.55, LUZ, 17)
			if k > 0.2:
				_capim(p + Vector2(_sorte(x, f.y, 18) * 8.0 - 4.0, 3), 3)
				if _sorte(x, f.y, 19) < 0.12:
					_pedra(Pedras.SOLTA, p + Vector2(4, 9 + _sorte(x, f.y, 20) * 6.0),
							0.3 + _sorte(x, f.y, 21) * 0.2, LUZ, 22)
		x += 9.0


func _capim(p: Vector2, quantos: int) -> void:
	if caverna:
		return
	var cores := [Color8(98, 146, 50), Color8(112, 164, 56), Color8(78, 122, 46)]
	if not Rect2(5, 7, largura * T - 10, altura * T - 10).has_point(p):
		return
	for i in quantos:
		var base := p + Vector2(_sorte(p.x, p.y, 30 + i) * 10.0 - 5.0, _sorte(p.x, p.y, 40 + i) * 3.0)
		var alt := 3.0 + _sorte(p.x, p.y, 50 + i) * 4.0
		var cor: Color = cores[int(_sorte(p.x, p.y, 60 + i) * 3.0) % 3]
		var lado := _sorte(p.x, p.y, 70 + i) * 4.0 - 2.0
		tela.draw_line(base.round(), (base + Vector2(lado, -alt)).round(), cor, 1.0)
		tela.draw_line((base + Vector2(1, 0)).round(), (base + Vector2(1.0 + lado * 0.4, -alt * 0.6)).round(), cor, 1.0)
