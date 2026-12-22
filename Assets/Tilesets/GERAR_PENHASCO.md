TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Do not rewrite this prompt.
Output the image directly.

Match the attached reference images exactly: same rock texture, same
grey palette, same outline weight and same pixel size. Use the cave
entrance reference only for rock colour and shading, not for its shape.

================================================================
WHAT THIS IS
================================================================
A modular CLIFF / PLATEAU tileset for a top-down 3/4 view 16-bit
SNES style RPG. The pieces are square tiles that are placed side by
side to build a rocky mountain of any size.
No gradients, no anti-aliasing, no blur. Never isometric.

================================================================
LAYOUT
================================================================
Background: solid flat magenta #FF00FF.
GRID: exactly 3 columns by 5 rows = 15 square tiles, all the same size.
Thin straight magenta gutters between tiles and around the sheet.
NO text, NO numbers, NO frames, NO characters, NO trees, NO grass.
Output as PNG, portrait format.
Draw each tile as if it were 64 by 64 pixels.

Rows 1 to 4 are ONE single mountain seen from the front, cut into a
3 by 4 grid: draw it as one continuous shape, so that neighbouring
tiles match perfectly at their shared sides. The middle column must
repeat seamlessly left to right.

Where a tile is outside the mountain (beyond its rounded edge), paint
that area magenta.

================================================================
THE 15 TILES, left to right, top to bottom
================================================================
ROW 1 — back edge of the flat mountain top, seen from above
1. top left corner: irregular rim of rounded boulders on the upper
   side and on the left side
2. top edge: rim of boulders on the upper side only
3. top right corner: rim on the upper side and on the right side

ROW 2 — middle of the flat mountain top
1. left edge: rim of boulders on the left side only
2. plain rocky ground seen from above, calm, few details, seamless in
   all four directions
3. right edge: rim of boulders on the right side only

ROW 3 — upper half of the front wall
1. left end: the flat top breaks into a vertical rock wall, rounded
   outer left side
2. middle: the lip of the top on the upper part, vertical rock wall
   below it, running to the bottom of the tile
3. right end, rounded outer right side

ROW 4 — lower half of the front wall (continues row 3 exactly)
1. left end, resting on the ground, a few fallen stones at the foot
2. middle: the wall gets darker toward the base, seamless left to right
3. right end, resting on the ground

ROW 5 — extra pieces
1. inner corner: the front wall meets another part of the mountain on
   its left side, rock fills the whole tile
2. inner corner: the same, with the other part on its right side, rock
   fills the whole tile
3. a variation of the plain rocky ground with a small crack and two
   loose pebbles, seamless in all four directions

================================================================
FINAL CHECK
================================================================
- 3 columns by 5 rows, 15 square tiles, same size.
- Rows 1 to 4 read as one single mountain.
- The wall is clearly VERTICAL and the top is clearly FLAT: the two
  must never look like the same surface.
- No text anywhere.
