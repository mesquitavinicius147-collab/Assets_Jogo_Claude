"""Imagem base de um pedido de mapa -> assets/mapas/<nome>.png, com 64 px por bloco.
Uso: python3 processar_base.py <nome> <bloco em px na base> <colunas> <linhas>"""
import glob
import os
import sys
from PIL import Image
from gemini_lib import RAIZ

nome, bloco, cols, linhas = sys.argv[1], float(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
im = Image.open(glob.glob(os.path.join(RAIZ, "Assets/Mapas/%s_base.*" % nome))[0]).convert("RGB")
k = 64 / bloco
im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
tela = Image.new("RGB", (cols * 64, linhas * 64))
tela.paste(im, (0, 0))
# a última linha pode ficar incompleta: estica a beirada de baixo
if im.height < tela.height:
    tela.paste(im.crop((0, im.height - 1, im.width, im.height)).resize((im.width, tela.height - im.height)), (0, im.height))
os.makedirs(os.path.join(RAIZ, "RPG_Jogo/assets/mapas"), exist_ok=True)
tela.save(os.path.join(RAIZ, "RPG_Jogo/assets/mapas/%s.png" % nome))
