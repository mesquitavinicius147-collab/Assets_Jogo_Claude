# Pontes e cais: pedidos para o Gemini

São **3 pedidos**, um de cada vez. Em cada um:

1. Anexe a imagem `REFERENCIA_PONTES.png` (casa de pesca, ponte atual, toco com corda e igreja).
2. Copie o bloco inteiro e cole no Gemini.
3. Salve em PNG, com o nome indicado, nesta pasta.

| Pedido | O que sai | Nome do arquivo |
|---|---|---|
| 1 | 3 pontes deitadas (atravessa da esquerda para a direita) | `pontes_horizontais.png` |
| 2 | 3 pontes em pé (atravessa de cima para baixo) | `pontes_verticais.png` |
| 3 | Cais da casa de pesca | `cais_pesca.png` |

No jogo, o meio de cada ponte será caminhável e as muretas terão colisão.

---

## Pedido 1: pontes horizontais

```
TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Output the image directly.

The attached reference image shows buildings and props of our game.
Match its art style, outline weight, palette and pixel block size exactly.

ART STYLE
2D pixel art for a top-down 16-bit SNES JRPG, 3/4 view. Cozy medieval
fantasy village. Thick dark outline, saturated colors, 2 to 3 shading
tones per color. No gradients, no anti-aliasing, no blur.

BACKGROUND
Solid flat magenta #FF00FF everywhere. NO water, NO grass, NO sand,
NO ground, NO shadows, NO text, NO characters, NO UI.
Never use pink or purple on the bridges. PNG, square 1:1 format.

LAYOUT
THREE bridges stacked one above the other, with wide magenta space
between them. All three have EXACTLY the same size and proportions.
Each bridge is walked from LEFT to RIGHT.

GEOMETRY OF EVERY BRIDGE (very important)
- Total size: 6 units long by 3 units tall (1 unit = one floor tile,
  a character is about 1 unit wide).
- MIDDLE band, 2 units tall: the walkway. Seen from above, completely
  FLAT, clear and unobstructed from the left edge to the right edge.
- TOP edge, half a unit: low back parapet, a thin straight wall or rail.
- BOTTOM edge, half a unit: low front parapet, a thin straight wall or
  rail.
- Perfectly straight and horizontal. NO perspective tilt, NO curve in
  the walkway, NO stairs, NO ramps.
- The two ends are open, so the player can walk in and out.
- The central part repeats evenly: regular planks or stones with the
  same spacing, so the bridge can be made longer by copying the middle.

THE THREE BRIDGES, top to bottom
1. WOOD: brown plank walkway (planks running across), wooden rails with
   short posts, a thicker post at each of the four corners.
2. GREY STONE: cobblestone walkway, low stone block parapets, a square
   stone pillar at each corner, a low stone arch visible under the
   front parapet.
3. OLD MOSSY STONE: same shape as bridge 2, darker worn stones with
   patches of green moss and a few cracks.
```

---

## Pedido 2: pontes verticais

```
TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Output the image directly.

The attached reference image shows buildings and props of our game.
Match its art style, outline weight, palette and pixel block size exactly.

ART STYLE
2D pixel art for a top-down 16-bit SNES JRPG, 3/4 view. Cozy medieval
fantasy village. Thick dark outline, saturated colors, 2 to 3 shading
tones per color. No gradients, no anti-aliasing, no blur.

BACKGROUND
Solid flat magenta #FF00FF everywhere. NO water, NO grass, NO sand,
NO ground, NO shadows, NO text, NO characters, NO UI.
Never use pink or purple on the bridges. PNG, landscape 4:3 format.

LAYOUT
THREE bridges side by side, with wide magenta space between them.
All three have EXACTLY the same size and proportions.
Each bridge is walked from TOP to BOTTOM of the image.

GEOMETRY OF EVERY BRIDGE (very important)
- Total size: 3 units wide by 6 units long (1 unit = one floor tile,
  a character is about 1 unit wide).
- MIDDLE band, 2 units wide: the walkway. Seen from above, completely
  FLAT, clear and unobstructed from the top edge to the bottom edge.
- LEFT edge, half a unit: low parapet, a thin straight wall or rail.
- RIGHT edge, half a unit: low parapet, a thin straight wall or rail.
- Perfectly straight and vertical. NO perspective tilt, NO curve, NO
  stairs, NO ramps.
- The top and bottom ends are open, so the player can walk in and out.
- The central part repeats evenly: regular planks or stones with the
  same spacing, so the bridge can be made longer by copying the middle.

THE THREE BRIDGES, left to right
1. WOOD: brown plank walkway (planks running across), wooden rails with
   short posts, a thicker post at each of the four corners.
2. GREY STONE: cobblestone walkway, low stone block parapets, a square
   stone pillar at each corner.
3. OLD MOSSY STONE: same shape as bridge 2, darker worn stones with
   patches of green moss and a few cracks.
```

---

## Pedido 3: cais da casa de pesca

```
TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Output the image directly.

The attached reference image shows our fishing house (the dark wooden
building with nets and hanging fish). The pier you draw is PART OF THAT
HOUSE: use EXACTLY the same wood as its porch, walls and stairs.

WOOD COLORS (use only these for the wood)
#503a30 #644d3e #73543f #7c6048 #896e54 #967e63
Weathered greyish brown. NOT orange, NOT red, NOT bright.

ART STYLE
2D pixel art for a top-down 16-bit SNES JRPG, 3/4 view. Thick dark
outline, 2 to 3 shading tones per color, same pixel block size as the
house. No gradients, no anti-aliasing, no blur.

BACKGROUND
Solid flat magenta #FF00FF everywhere. NO water, NO grass, NO sand,
NO ground, NO shadows, NO text, NO characters, NO boat.
PNG, landscape 4:3 format.

WHAT TO DRAW
ONE single wooden fishing pier: a STRAIGHT, HORIZONTAL RECTANGLE.

- Total size: 6 units long by 3 units tall (1 unit = one floor tile,
  a character is about 1 unit wide). Twice as wide as it is tall.
- It goes from LEFT to RIGHT. The left end is open: it joins the house
  porch.
- The deck is made of straight horizontal planks, exactly like the
  square plank bridge in the reference image, only longer.
- NO diagonal view, NO isometric view, NO rotation. Every edge is
  perfectly horizontal or perfectly vertical on the screen.
- NO L shape, NO side platform, NO branches.

DETAILS
- Flat deck of worn planks seen from above, no stairs, no ramps.
- Short thick round wooden posts only along the TOP edge, BOTTOM edge
  and RIGHT end, some joined by a sagging rope.
- Short support piles visible under the bottom edge, as if standing in
  water.
- Nothing on the deck: no crates, no barrels, no fishing gear.
- The middle of the deck is completely clear for walking.
```
