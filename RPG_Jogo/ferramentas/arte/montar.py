import sys, os
from PIL import Image
RAIZ = "/tmp/ct/releases/Nov-2015"
def carregar(rel):
    return Image.open(os.path.join(RAIZ, rel)).convert("RGBA")
def compor(camadas):
    base = carregar(camadas[0])
    out = Image.new("RGBA", base.size, (0,0,0,0))
    for c in camadas:
        im = carregar(c)
        if im.size != out.size:
            n = Image.new("RGBA", out.size, (0,0,0,0))
            n.paste(im, ((out.width-im.width)//2, out.height-im.height), im)
            im = n
        out.alpha_composite(im)
    return out
