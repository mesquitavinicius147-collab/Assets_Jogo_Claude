extends Node2D
##============================================================================
## LUZ DE FOGO (ver MAPA.md): luz quente que treme + chama animada.
## Vale para qualquer mapa: basta a figura estar na tabela FOGOS.
##============================================================================
const RAIO := 192             # diâmetro da luz, em pixels do mundo
const FORCA_DIA := 0.4
const FORCA_NOITE := 0.95
const QUADROS := 8
const POR_SEGUNDO := 11.0

## figura -> [onde fica o fogo (a partir do meio da imagem), tamanho da chama]
const FOGOS := {
	"tocha_caverna": [[Vector2(0.0, -29.0), 0.8]],
	"braseiro_cav": [[Vector2(0.0, -15.0), 1.1]],
	"lanterna": [[Vector2(0.0, 6.0), 0.55]],
	"poste_lampiao": [[Vector2(8.5, -19.0), 0.45]],
	# a fornalha da forja já tem o fogo desenhado: tamanho 0 = só a luz
	"casa_forja_fachada": [[Vector2(66.0, 44.0), 0.0]],
	# a boca da caverna tem duas tochas
	# a porta da sala do chefe, com uma tocha de cada lado
	"entrada_chefe": [[Vector2(-51.0, -6.0), 0.8], [Vector2(51.0, -6.0), 0.8]],
	"entrada_caverna": [[Vector2(-37.5, -6.0), 1.0], [Vector2(37.5, -6.0), 1.0]],
}

static var sempre_escuro := false      # caverna: a força de noite vale sempre
var tamanho_chama := 1.0
var _luz := PointLight2D.new()
var _brilho := Sprite2D.new()
var _chama: Sprite2D = null
var _t := randf() * 10.0       # cada fogo treme no seu tempo


## Acende os fogos da figura "caminho" dentro do nó dela. "meio" é o centro
## da figura no sistema do nó.
static func acender(no: Node2D, caminho: String, meio: Vector2 = Vector2.ZERO) -> void:
	for item in FOGOS.get(caminho.get_file().get_basename(), []):
		var fogo: Node2D = load("res://scripts/luz_fogo.gd").new()
		fogo.position = meio + item[0]
		fogo.set("tamanho_chama", item[1])
		no.add_child(fogo)


func _ready() -> void:
	_luz.texture = _disco(RAIO, Color.WHITE)
	_luz.color = Color(1.0, 0.6, 0.25)
	add_child(_luz)
	_brilho.texture = _disco(48, Color(1.0, 0.55, 0.15))
	_brilho.material = _aditivo()
	add_child(_brilho)
	if tamanho_chama <= 0.0:
		return
	_chama = Sprite2D.new()
	_chama.texture = Dados.carregar_textura("mapa/chama.png")
	_chama.hframes = QUADROS
	_chama.scale = Vector2.ONE * tamanho_chama
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED   # fogo não escurece
	_chama.material = mat
	add_child(_chama)


func _aditivo() -> CanvasItemMaterial:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return mat


func _disco(lado: int, cor: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([cor, Color(cor, 0.4), Color(cor, 0.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = lado
	t.height = lado
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _process(delta: float) -> void:
	_t += delta
	var treme := 1.0 + sin(_t * 11.0) * 0.07 + sin(_t * 23.0) * 0.05
	var noite := sempre_escuro or Relogio.e_noite()
	_luz.energy = (FORCA_NOITE if noite else FORCA_DIA) * treme
	_luz.texture_scale = 0.97 + treme * 0.03
	_brilho.modulate.a = (0.42 if noite else 0.26) * treme
	if _chama != null:
		_chama.frame = int(_t * POR_SEGUNDO) % QUADROS
