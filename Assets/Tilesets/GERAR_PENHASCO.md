TASK: Generate ONE image from the specification below.
Do not reply with text. Do not ask questions. Do not rewrite this prompt.
Output the image directly.

================================================================
REFERENCES
================================================================
Attached image 1 (cave entrance): copy its ROCKS exactly. Same rounded
boulders, same neutral grey colours with a few warm highlights, same
thick dark outline, same light from above, same pixel size.
Attached image 2 (green and brown map): use it ONLY to understand HOW
a cliff is built (grass on top, tall wall of round stones, stone rim
all around, smooth curves and diagonals). Do NOT copy its colours.

================================================================
WHAT THIS IS
================================================================
A modular autotile CLIFF set for a top-down 3/4 view 16-bit SNES RPG.
Square tiles placed side by side build a plateau of ANY shape.
No gradients, no anti-aliasing, no blur. Never isometric.

================================================================
THE MOST IMPORTANT RULES
================================================================
1. Background: solid flat magenta #FF00FF.
2. NEVER draw grass, dirt or ground of any kind. NEVER draw shadows on
   the ground. Everything that is not rock must be pure magenta. The
   game draws the grass itself.
3. The outline of the rock against magenta is IRREGULAR and bumpy,
   following the boulders. Never a straight ruler line, never a square
   corner.
4. All boulders in the whole sheet have the same size: about one quarter
   of a tile wide.
5. RIM tiles: the rim is a single row of boulders, always the SAME
   thickness (about one third of the tile), always touching the side of
   the tile named in the description, so that any two rim tiles connect.
6. WALL tiles: boulders continue across the left and right sides, so any
   wall tile connects to any other wall tile.

================================================================
LAYOUT
================================================================
GRID: exactly 6 columns by 6 rows = 36 square tiles, all the same size.
Thin straight magenta gutters between tiles and around the sheet.
NO text, NO numbers, NO frames, NO characters, NO trees.
Output as PNG, square image. Draw each tile as if it were 64 x 64.

================================================================
THE 36 TILES, left to right, top to bottom
================================================================
ROW 1 - PLATEAU RIM, straight and outer curves (rest of tile magenta)
1. rim along the TOP side, running left to right
2. a second variation of tile 1
3. rim along the LEFT side, running top to bottom
4. rim along the RIGHT side, running top to bottom
5. OUTER curve, rounded: rim comes up the left side and turns right
   along the top side (top left corner of a plateau)
6. OUTER curve, rounded: top right corner of a plateau

ROW 2 - PLATEAU RIM, inner curves and diagonals
1. INNER curve: only a small rounded group of boulders in the TOP LEFT
   corner, joining a rim on the left neighbour and one above
2. INNER curve: the same in the TOP RIGHT corner
3. 45 degree DIAGONAL rim from the bottom left corner to the top right
   corner, plateau below the line
4. 45 degree DIAGONAL rim from the top left corner to the bottom right
   corner, plateau below the line
5. rounded transition from a top rim into the diagonal of tile 3
6. rounded transition from a top rim into the diagonal of tile 4

ROW 3 - WALL, TOP part (the edge where the plateau drops). The upper
edge is a bumpy lip of lighter capstones over magenta
1. straight middle
2. straight middle, second variation
3. LEFT end, rounded outer side, magenta outside
4. RIGHT end, rounded outer side, magenta outside
5. INNER corner: wall meets higher rock on its LEFT, fully filled
6. INNER corner: wall meets higher rock on its RIGHT, fully filled

ROW 4 - WALL, MIDDLE part (continues row 3 straight down)
1. straight middle
2. straight middle, second variation
3. LEFT end, rounded and irregular outer side
4. RIGHT end, rounded and irregular outer side
5. INNER corner, continues row 3 tile 5
6. INNER corner, continues row 3 tile 6

ROW 5 - WALL, BOTTOM part (continues row 4). Darker stones; the lower
edge is an irregular line of stones resting on the floor, magenta below
1. straight middle
2. straight middle, second variation
3. LEFT end, rounded foot with two small fallen stones
4. RIGHT end, rounded foot with two small fallen stones
5. INNER corner, continues row 4 tile 5
6. INNER corner, continues row 4 tile 6

ROW 6 - DIAGONAL WALLS, 45 degrees, and details
1. TOP piece of a wall RISING to the right: only the lower right
   triangle is rock, with the capstone lip along the diagonal from the
   bottom left corner to the top right corner; the rest magenta
2. BOTTOM piece of a wall RISING to the right: only the upper left
   triangle is rock, its foot along the same diagonal; the rest magenta
3. TOP piece of a wall FALLING to the right: only the lower left
   triangle is rock, lip from the top left to the bottom right corner
4. BOTTOM piece of a wall FALLING to the right: only the upper right
   triangle is rock, foot along the same diagonal
5. wall straight middle with a little green moss between the stones
6. a few small loose pebbles alone on magenta

================================================================
FINAL CHECK BEFORE YOU OUTPUT
================================================================
- 6 x 6 = 36 square tiles in the order above.
- No grass, no ground, no shadows: only rock and magenta.
- No straight ruler edges and no square corners on any silhouette.
- Rim thickness is identical in all rim tiles.
- Rows 3, 4 and 5 stacked vertically form one tall continuous wall.
