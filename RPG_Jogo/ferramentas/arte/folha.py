import sys, os, math
from PIL import Image, ImageDraw
# uso: folha.py saida.png zoom col  arq1 arq2 ...
saida, zoom, cols = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
arqs = sys.argv[4:]
CEL_W, ROT = 0, 12
ims = []
for a in arqs:
    try: im = Image.open(a).convert("RGBA")
    except Exception: continue
    ims.append((os.path.basename(a)[:-4], im))
if not ims: sys.exit("nada")
w = max(i.width for _, i in ims) * zoom
h = max(i.height for _, i in ims) * zoom
cw, ch = max(w, 70), h + ROT + 6
rows = math.ceil(len(ims) / cols)
out = Image.new("RGBA", (cols * cw + 8, rows * ch + 8), (26, 28, 38, 255))
d = ImageDraw.Draw(out)
for k, (nome, im) in enumerate(ims):
    x = 4 + (k % cols) * cw; y = 4 + (k // cols) * ch
    d.rectangle([x, y, x + cw - 3, y + h + 1], fill=(44, 46, 60, 255))
    z = im.resize((im.width * zoom, im.height * zoom), Image.NEAREST)
    out.paste(z, (x + (cw - z.width) // 2, y + (h - z.height) // 2), z)
    d.text((x + 2, y + h + 2), nome[:16], fill=(205, 210, 225))
out.save(saida)
print(saida, out.size, len(ims), "peças")
