# Sala do chefe: muros, escadas, altar e decoração (pedido ao Gemini)

Anexar três imagens: `REFERENCIA_ESTILO.png`, `CAVERNA.jpeg` (para a pedra) e
`ENTRADA_BOSS_CAVERNA1.jpeg` (para o símbolo do dragão).
Salvar o resultado em PNG nesta pasta como `SALA_CHEFE.jpeg`.

No jogo o bloco tem 32 px. O recorte é feito por
`RPG_Jogo/ferramentas/arte/processar_caverna.py`.

```
TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Output the image directly.

Match the attached references: same outline weight, same pixel block
size, same stone texture as the tileset reference.

ART STYLE
2D pixel art tileset for a top-down 16-bit SNES JRPG, 3/4 view from the
south, ancient dragon prison inside a cave. Thick dark outline, 2 to 3
shading tones per color. No gradients, no anti-aliasing, no blur, no
isometric view, no perspective rotation: every wall and stair is aligned
with the image edges.

STONE PALETTE (mandatory for EVERY stone)
Use ONLY this grey ramp: #2E2C36, #3F3E48, #54575C, #676B6C, #86877F,
#A39D90. Banners are dark red #702022 with a tan and rust dragon emblem.
Gold is #E0A622. Bone is #D8CCA8.

TECHNICAL RULES
Background: solid flat magenta #FF00FF. No grid lines, no text, no
characters, no monsters, no cast shadows, no flames. Never use pink or
purple. Square PNG. An exact grid of 6 columns by 6 rows, equal cells,
wide magenta gap between cells. Tiles marked "seamless" fill their cell
edge to edge. Objects are centered in their cell.

ROW 1 - RAISED PLATFORM (seen from the south)
1. platform floor, rectangular stone bricks (seamless)
2. the same floor with cracks and old scratches (seamless)
3. front wall of the platform: same bricks as the room back wall, with a
   flat coping stone on top (seamless sideways)
4. front wall, LEFT corner end
5. front wall, RIGHT corner end
6. front wall with an iron ring and a hanging broken chain

ROW 2 - LOW STONE WALL AROUND THE PLATFORM
1. side wall running top to bottom, on the LEFT edge (seamless vertically)
2. side wall running top to bottom, on the RIGHT edge (seamless vertically)
3. top-left corner of the low wall
4. top-right corner of the low wall
5. bottom-left end post of the low wall
6. bottom-right end post of the low wall

ROW 3 - STAIRS (all go UP toward the top of the image)
1. stone stairs, middle piece, four clear steps (seamless sideways)
2. stone stairs with a low stone side rail on the LEFT
3. stone stairs with a low stone side rail on the RIGHT
4. bottom step, slightly wider, worn
5. top step where the stairs meet the platform floor
6. broken rubble of a fallen step

ROW 4 - PILLARS AND ALTAR
1. tall carved stone pillar with a square capital, 2 cells of presence
2. tall pillar with a dragon head carved near the top
3. broken pillar stump
4. LEFT half of an ancient sacrificial stone altar with old dark red stains
5. RIGHT half of the same altar (the two halves join exactly)
6. small stone offering bowl on a pedestal

ROW 5 - BANNERS, WEBS AND BONES
1. hanging red banner with the SAME dragon emblem as the door reference
2. torn and faded version of that banner
3. large cobweb for a top-left corner
4. large cobweb for a top-right corner
5. skeleton of a fallen warrior with a broken sword and shield
6. heap of skulls and bones

ROW 6 - TREASURE AND DETAILS
1. small pile of gold ore nuggets
2. smaller scattered gold nuggets
3. rusty helmet and broken spear on the ground
4. iron chain coiled on the floor
5. iron ring anchored in a stone block
6. brazier on a stone base, NO flame

FINAL CHECK
Every stone uses the same grey ramp. Exactly 6 x 6 cells, in this order.
Stairs go UP toward the top. The banner emblem matches the door.
```
