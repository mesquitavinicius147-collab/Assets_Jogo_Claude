TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Do not rewrite this prompt.
Output the image directly.

If a reference image is attached to this message, match its art style,
outline weight, palette and pixel resolution exactly.

================================================================
ART STYLE
================================================================
2D pixel art objects for a top-down 16-bit SNES JRPG, in 3/4 view:
we see the top of each object and its front side, facing the viewer.
Cozy medieval fantasy village style.
Thick dark outline, saturated colors, 2 to 3 shading tones per color.
Warm browns for wood, cool greys for stone and iron, lush greens.
No gradients, no anti-aliasing, no blur.
Never sci-fi, never modern.

================================================================
TECHNICAL RULES — MANDATORY
================================================================
Background: solid flat magenta #FF00FF, uniform across the whole image.
No gradient, no texture, no grid lines, no checkerboard, no vignette.

Every object stands ALONE on the magenta background:
NO floor, NO grass, NO ground, NO rug or tile under it.
NO shadows on the background. NO glow halos, NO floating sparkles.

NEVER use pink, magenta or hot purple on any object, because the
background is magenta. Use red, blue, green, cyan or dark violet-blue.

NO text. NO letters or numbers anywhere, not on signs, books or labels.
NO frames, NO borders, NO boxes behind objects, NO watermark, NO UI.
NO characters, NO animals.

Output as a PNG file, never JPEG. Use a PORTRAIT image in 4:5 format.

PIXEL RESOLUTION: use the same pixel block size as an 88 pixel tall
character sprite. Every block is the same size in the whole image.

================================================================
LAYOUT
================================================================
ONE sprite sheet with 80 DIFFERENT objects.
GRID: exactly 8 columns by 10 rows, 80 cells, equal size, no gaps.
Every object is centered horizontally in its own cell and rests on
the bottom of the cell. Nothing touches or crosses into another cell.
Objects appear left to right in the exact order listed below.
Never repeat an object, never skip one.

SCALE: keep real-world proportions relative to a person.
Big objects (beds, wardrobes, trees, stalls) fill most of their cell.
Small objects (candles, buckets, sacks) are drawn smaller, never
enlarged to fill the cell. The pixel block size never changes.

================================================================
MATCHING PAIRS — READ CAREFULLY
================================================================
Some objects come in pairs: the same object BEFORE and AFTER the
player uses it. The second one must look like the SAME object:
same shape, same size, same outline, same colors, same position in the
cell. Only the described part changes.

- Row 2 is the stump of the tree DIRECTLY ABOVE it in row 1, column by
  column. Same bark color and texture, SAME TRUNK WIDTH, same roots.
  A stump is never wider than the trunk it came from.
- In row 3 each ore rock is followed, on its right, by the SAME rock
  with the ore removed.

================================================================
THE 80 OBJECTS — OUTDOOR AND WORLD PROPS, 10 rows of 8
================================================================
ROW 1 — TREES (all fill the full cell height)
1. a big round green oak tree
2. a tall dark green pine tree
3. a white birch tree with light green leaves
4. an apple tree with small red apples
5. a dead bare grey tree with twisted branches
6. a weeping willow tree
7. a small young sapling
8. an autumn tree with orange leaves

ROW 2 — CUT TREE STUMPS (one for each tree above, same column)
Each one is the tree directly above it after being chopped down with an
axe: ONLY the bottom of its own trunk is left.

SIZE — THE MOST IMPORTANT RULE OF THIS ROW
Stumps are SMALL. Each stump is EXACTLY as wide as the trunk of the tree
above it, at the base of that trunk. Its left and right edges line up
vertically with the left and right edges of that trunk.

Exact size of each stump, measured against the height of the tree
directly above it (the tree fills its cell, so this is also the size
inside the cell). Example: if the oak is 100 pixels tall, its stump is
19 pixels wide and 14 pixels tall.

| column | tree          | stump WIDTH        | stump HEIGHT       |
|--------|---------------|--------------------|--------------------|
| 1      | oak           | 19% of tree height | 14% of tree height |
| 2      | pine          | 18% of tree height | 12% of tree height |
| 3      | birch         | 12% of tree height |  9% of tree height |
| 4      | apple tree    | 19% of tree height | 13% of tree height |
| 5      | dead tree     | 33% of tree height | 26% of tree height |
| 6      | willow        | 23% of tree height | 16% of tree height |
| 7      | sapling       | 27% of tree height | 25% of tree height |
| 8      | autumn tree   | 19% of tree height | 14% of tree height |

So in every cell of row 2, about 80% of the width and 85% of the height
stay EMPTY magenta. The stump sits at the bottom center of its cell,
exactly below the trunk of the tree above.
- The roots are the same small roots the tree above already shows at its
  base, no bigger.
- NEVER enlarge a stump to fill the cell. Use the same pixel block size as
  the tree above.
WRONG: a big fat log stump that fills the cell, much wider than the
trunk of its tree.
RIGHT: a small stump, the bottom of the same trunk, cut flat, same width.

The cut top is flat and shows pale wood with growth rings.
NO leaves and NO branches, except the sapling stub.
Bark color and texture match the tree above.
1. the oak stump, brown bark, same width as the oak trunk
2. the pine stump, dark reddish-brown bark, same width as the pine trunk
3. the birch stump, white bark with black marks, thin like the birch trunk
4. the apple tree stump, brown bark, same width as the apple tree trunk
5. the dead tree stump, grey dry cracked bark, same width as its trunk
6. the willow stump, brown bark, same width as the willow trunk
7. the sapling cut down: a tiny thin stub, as thin as the sapling stem,
   with one small leaf
8. the autumn tree stump, brown bark, same width as its trunk

ROW 3 — ORE ROCKS AND THE SAME ROCKS ALREADY MINED (pairs)
1. a grey rock with orange-brown copper veins
2. the SAME rock as number 1, but with NO copper: plain grey stone,
   small dark empty dents where the copper was
3. a grey rock with dark blue-grey iron veins
4. the SAME rock as number 3, but with NO iron: plain grey stone,
   small dark empty dents where the iron was
5. a grey rock with bright yellow gold nuggets
6. the SAME rock as number 5, but with NO gold: plain grey stone,
   small dark empty dents where the nuggets were
7. a rock with glowing blue crystals growing out of it
8. the SAME rock as number 7, but with NO crystals: plain grey stone,
   broken crystal bases left as small dark stubs, no glow

ROW 4 — ROCKS AND STONES
1. a big grey boulder
2. a cluster of three small grey rocks
3. a grey rock covered in green moss
4. a cracked empty grey rock, split in two
5. a large flat grey stone slab
6. a tall standing stone, like an old menhir
7. a small pile of grey gravel
8. a grey rock half buried in the ground

ROW 5 — WILD PLANTS
1. a cluster of red mushrooms with white spots
2. a cluster of brown forest mushrooms
3. a clump of tall cattail reeds
4. a green lily pad with a white flower
5. a large green fern
6. a tall sunflower
7. a green bush with red berries
8. an orange pumpkin with a leaf

ROW 6 — FARM
1. a patch of golden wheat
2. a row of carrot leaves sticking out of brown soil
3. a green cabbage in soil
4. a round haystack
5. a scarecrow with a straw hat
6. a long wooden water trough
7. a straw beehive on a wooden stand
8. a wooden wheelbarrow

ROW 7 — VILLAGE AND MARKET
1. a wooden market stall with a red and cream striped awning
2. a wooden two-wheeled cart
3. a canvas tent
4. a blank wooden notice board on two posts, no letters
5. a round stone fountain with blue water
6. a stone statue of a knight with a sword
7. a flag pole with a blue banner
8. a campfire with burning logs ringed by stones

ROW 8 — RUINS, GRAVEYARD AND SEWER
1. a rounded stone gravestone, no letters
2. a stone cross grave marker
3. a small pile of old bones
4. a broken stone pillar
5. an intact stone pillar
6. a lit torch on a tall iron stand
7. a round stone sewer pipe opening with dripping green water
8. a white spider web

ROW 9 — WATER AND WOODCUTTING
1. a small wooden rowboat
2. a short wooden dock pier section
3. a wooden mooring post with a coiled rope
4. a pile of fishing nets
5. a wooden barrel full of fish
6. a pile of cut logs
7. a chopping block with an axe stuck in it
8. a fallen hollow log covered in moss

ROW 10 — CAMP AND TRAINING
1. a wooden ladder leaning upright
2. a rolled bedroll
3. an iron cauldron hanging on a wooden tripod over a small fire
4. a round archery target on a wooden stand
5. a straw training dummy on a wooden post
6. a wooden cart wheel lying flat
7. a standing iron lantern on the ground, lit
8. a wooden rack drying animal hides

================================================================
FINAL CHECK BEFORE YOU OUTPUT
================================================================
- 8 columns by 10 rows = 80 cells, each with exactly one object.
- Each stump in row 2 matches the tree directly above it and is EXACTLY
  as wide as that tree's trunk, never wider, following the size table
  (most of each stump cell is empty magenta).
- Each mined rock in row 3 is the same rock as its left neighbor, only
  without the ore.
- Objects follow the listed order, left to right, top to bottom.
- Nothing stands on a floor or on grass. No shadows.
- No pink or magenta on any object.
- Background is flat magenta everywhere.
- There is no text anywhere in the image.
