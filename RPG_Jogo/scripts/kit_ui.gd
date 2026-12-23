class_name KitUI
extends RefCounted
##============================================================================
## KIT DE INTERFACE — as peças do UI KIT do Gemini (assets/sprites/ui/kit).
##============================================================================
## Toda moldura, botão e espaço de item do jogo sai daqui, esticado em
## 9 partes: os cantos ficam do tamanho original e só o miolo estica.
## Assim um painel de 200 px e um de 900 px têm a mesma moldura.
##============================================================================

## Margem (em px da imagem) que não estica, por peça.
const MARGENS := {
	"painel_escuro": 30, "painel_claro": 30, "painel_pequeno": 22,
	"caixa_dialogo": 22, "slot": 16, "slot_sel": 16, "slot_tranca": 16,
	"slot_mini": 13, "slot_redondo": 20, "botao": 20, "botao_hover": 20,
	"botao_press": 20, "aba": 18, "aba_sel": 18, "capsula": 20,
	"barra_moldura": 18, "placa_nome": 22,
}


static func tex(nome: String) -> Texture2D:
	return Dados.carregar_textura("ui/kit/%s.png" % nome)


static func margem(nome: String) -> int:
	return int(MARGENS.get(nome, 16))


## Caixa de estilo pronta para PanelContainer / Button.
static func estilo(nome: String, conteudo: float = -1.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex(nome)
	var m := float(margem(nome))
	s.texture_margin_left = m
	s.texture_margin_right = m
	s.texture_margin_top = m
	s.texture_margin_bottom = m
	var c := m * 0.75 if conteudo < 0.0 else conteudo
	s.content_margin_left = c
	s.content_margin_right = c
	s.content_margin_top = c * 0.8
	s.content_margin_bottom = c * 0.8
	# botão: a borda dourada é grossa nos lados, a palavra precisa de folga
	if nome.begins_with("botao"):
		s.content_margin_left = c + 6.0
		s.content_margin_right = c + 6.0
	return s


## Desenha a peça esticada em 9 partes dentro de r (para _draw).
## `fino` < 1 encolhe os cantos (moldura mais delicada em caixa pequena).
static func desenhar(ci: CanvasItem, nome: String, r: Rect2, fino: float = 1.0,
		cor: Color = Color.WHITE) -> void:
	var t := tex(nome)
	if t == null:
		return
	var m := float(margem(nome))
	var tw := float(t.get_width())
	var th := float(t.get_height())
	var d := minf(m * fino, minf(r.size.x, r.size.y) * 0.5)
	var xs_src := [0.0, m, tw - m, tw]
	var ys_src := [0.0, m, th - m, th]
	var xs_dst := [r.position.x, r.position.x + d, r.end.x - d, r.end.x]
	var ys_dst := [r.position.y, r.position.y + d, r.end.y - d, r.end.y]
	for i in range(3):
		for j in range(3):
			var src := Rect2(xs_src[j], ys_src[i], xs_src[j + 1] - xs_src[j], ys_src[i + 1] - ys_src[i])
			var dst := Rect2(xs_dst[j], ys_dst[i], xs_dst[j + 1] - xs_dst[j], ys_dst[i + 1] - ys_dst[i])
			if dst.size.x > 0.5 and dst.size.y > 0.5:
				ci.draw_texture_rect_region(t, dst, src, cor)


## Linha de base para o texto ficar no MEIO (na altura) de `cy`. Regra dos
## menus: palavra com moldura atrás fica centrada nela (CLAUDE.md, seção 7).
static func base_texto(fonte: Font, tam: int, cy: float) -> float:
	return cy + (fonte.get_ascent(tam) - fonte.get_descent(tam)) * 0.5


## Meio da parte lisa da fita, em fração da altura (embaixo ficam os rabichos).
const MIOLO_FITA := 0.34


## Faixa de título (fita azul) centrada em `centro`, com a largura do texto.
static func faixa(ci: CanvasItem, centro: Vector2, largura: float, altura: float = 40.0,
		nome: String = "faixa_azul") -> void:
	var t := tex(nome)
	if t == null:
		return
	var tw := float(t.get_width())
	var th := float(t.get_height())
	var esc := altura / th
	var ponta := tw * 0.30
	var pd := ponta * esc
	var x0 := centro.x - largura * 0.5
	var y0 := centro.y - altura * 0.5
	ci.draw_texture_rect_region(t, Rect2(x0, y0, pd, altura), Rect2(0, 0, ponta, th))
	ci.draw_texture_rect_region(t, Rect2(x0 + pd, y0, largura - 2.0 * pd, altura),
		Rect2(ponta, 0, tw - 2.0 * ponta, th))
	ci.draw_texture_rect_region(t, Rect2(x0 + largura - pd, y0, pd, altura),
		Rect2(tw - ponta, 0, ponta, th))
