import sys, os, random
sys.path.insert(0, "/home/claude/arte")
from paleta import gradar, RAMPAS
from montar import compor
from gerar_mapa import ler, girar_matiz, C
from PIL import Image, ImageDraw
import numpy as np

CT = "/tmp/ct/releases/Nov-2015"
DEST = "/home/claude/rpg_projeto/assets/sprites"
random.seed(11)

def recortar(im):
    """Encolhe para o conteúdo visível, com 1px de folga."""
    bb = im.getbbox()
    return im.crop(bb) if bb else im

def em_caixa(im, lado):
    im = recortar(im)
    e = min((lado - 2) / im.width, (lado - 2) / im.height, 1.0)
    if e < 1.0:
        im = im.resize((max(1, int(im.width * e)), max(1, int(im.height * e))), Image.LANCZOS)
    out = Image.new("RGBA", (lado, lado), (0, 0, 0, 0))
    out.paste(im, ((lado - im.width) // 2, (lado - im.height) // 2), im)
    return out

def tira(quadros):
    """Junta os quadros numa tira horizontal."""
    w, h = quadros[0].size
    out = Image.new("RGBA", (w * len(quadros), h), (0, 0, 0, 0))
    for i, q in enumerate(quadros):
        out.paste(q, (i * w, 0), q)
    return out

def deslocar(im, dx, dy):
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (dx, dy), im)
    return out

def andar(im):
    """3 quadros: parado, passo A, passo B. Tronco balança, corpo sobe."""
    a = im.copy()
    quadros = [a]
    for s in (1, -1):
        q = Image.new("RGBA", im.size, (0, 0, 0, 0))
        topo = im.crop((0, 0, im.width, int(im.height * 0.62)))
        base = im.crop((0, int(im.height * 0.62), im.width, im.height))
        q.paste(base, (0, int(im.height * 0.62) - 1), base)
        q.paste(topo, (s, -1), topo)
        quadros.append(q)
    return tira(quadros)

def pulsar(im, modo="sobe"):
    """2 quadros para monstro: um neutro e um respirando."""
    b = Image.new("RGBA", im.size, (0, 0, 0, 0))
    if modo == "voa":                       # asas recolhem
        e = im.resize((max(1, im.width - 4), im.height), Image.LANCZOS)
        b.paste(e, ((im.width - e.width) // 2, 1), e)
    elif modo == "escorre":                 # gosma achata
        e = im.resize((im.width + 2, max(1, im.height - 2)), Image.LANCZOS)
        b.paste(e, (-1, 2), e)
    else:
        b = deslocar(im, 0, -1)
    return tira([im, b])

# ------------------------------------------------------------------ FICHAS
PERSONAGENS = {
 "jogador":    (["player/base/human_m.png","player/legs/pants_blue.png","player/boots/middle_brown.png",
                 "player/body/leather_stud.png","player/hair/brown1.png",
                 "player/hand1/short_sword_slant.png","player/hand2/buckler_round.png"]),
 "npc_aldeao": (["player/base/human_m.png","player/legs/pants_brown.png","player/boots/short_brown2.png",
                 "player/body/shirt_white1.png","player/hair/brown2.png"]),
 "npc_soldado":(["player/base/human_m.png","player/legs/leg_armour01.png","player/boots/middle_gray.png",
                 "player/body/half_plate.png","player/hair/elf_black.png",
                 "player/hand1/long_sword_slant.png","player/hand2/shield_kite1.png"]),
 "npc_maga":   (["player/base/human_f.png","player/legs/pants_black.png","player/boots/middle_purple.png",
                 "player/body/robe_purple.png","player/hair/fem_black.png","player/hand1/staff_mage.png"]),
 "npc_curandeira":(["player/base/human_f.png","player/legs/pants_l_white.png","player/boots/middle_brown2.png",
                 "player/body/robe_white.png","player/hair/fem_yellow.png"]),
 "npc_arqueiro":(["player/base/elf_m.png","player/legs/pants_darkgreen.png","player/boots/middle_green.png",
                 "player/body/leather_short.png","player/hair/ponytail_yellow.png","player/hand1/bow.png"]),
 "npc_mercador":(["player/base/human_m.png","player/legs/pants_brown.png","player/boots/middle_ybrown.png",
                 "player/body/robe_green_gold.png","player/hair/brown1.png"]),
}

MONSTROS = {
 "rato":            ("mon/animals/quokka.png", {}, "sobe"),
 "slime_verde":     ("mon/amorphous/jelly.png", {"giro": 118, "sat": 0.95}, "escorre"),
 "slime_azul":      ("mon/amorphous/azure_jelly.png", {}, "escorre"),
 "morcego":         ("mon/animals/bat.png", {}, "voa"),
 "goblin":          ("mon/goblin.png", {"giro": 28, "sat": 0.85}, "sobe"),
 "aranha":          ("mon/animals/spider.png", {}, "sobe"),
 "lobo":            ("mon/animals/wolf.png", {}, "sobe"),
 "esqueleto":       ("mon/undead/skeletons/skeleton_humanoid_small.png", {}, "sobe"),
 "mago_sombrio":    ("mon/necromancer.png", {}, "sobe"),
 "dragao_filhote":  ("mon/dragons/swamp_dragon.png", {}, "voa"),
}

ITENS = {
 "pocao_vida":     ("item/potion/ruby.png", {}),
 "pocao_mana":     ("item/potion/brilliant_blue.png", {}),
 "pao":            ("item/food/bread_ration.png", {}),
 
 "moeda":          ("item/gold/08.png", {}),
 "cristal":        ("item/misc/misc_crystal.png", {}),
 "espada":         ("item/weapon/short_sword1.png", {}),
 "espada_prata":   ("item/weapon/rapier1.png", {"sat": 0.30, "luz": 1.25}),
 "espada_dev":     ("item/weapon/double_sword.png", {"giro": 40, "sat": 1.3, "luz": 1.2}),
 "capacete_couro": ("item/armour/headgear/elven_leather_helm.png", {}),
 "capacete_ferro": ("item/armour/headgear/helmet1.png", {}),
 
 "escudo_madeira": ("item/armour/shields/buckler1.png", {}),
 "escudo_ferro":   ("item/armour/shields/shield2.png", {}),
 "armadura_couro": ("item/armour/leather_armour1.png", {}),
 "armadura_ferro": ("item/armour/plate1.png", {}),
 "armadura_dev":   ("item/armour/gold_dragon_armour.png", {}),
 "botas_couro":    ("item/armour/boots1_brown.png", {}),
 "botas_ferro":    ("item/armour/boots2_jackboots.png", {"sat": 0.35, "luz": 1.1}),
 "botas_vento":    ("item/armour/boots4_green.png", {"giro": 150, "sat": 0.8, "luz": 1.15}),
 "luvas_couro":    ("item/armour/glove1.png", {}),
 "manoplas_ferro": ("item/armour/glove3.png", {"sat": 0.30, "luz": 1.15}),
 "manto_viajante": ("item/armour/cloak3.png", {}),
 "anel_safira":    ("item/ring/tourmaline.png", {"giro": -108, "sat": 1.25}),
 "anel_rubi":      ("item/ring/ruby.png", {}),
 
 "amuleto_vida":   ("item/amulet/crystal_green.png", {}),
 "amuleto_mana":   ("item/amulet/stone3_blue.png", {"sat": 1.15, "luz": 1.10}),
}

def item_peixe():
    im = Image.new("RGBA", (24, 24)); d = ImageDraw.Draw(im)
    d.polygon([(18,6),(20,12),(18,18),(8,17),(4,12),(8,7)], fill=C("aco", 1))
    d.polygon([(17,8),(18,12),(17,16),(9,15),(6,12),(9,9)], fill=C("aco", 3))
    d.polygon([(15,10),(16,12),(15,14),(10,13),(9,12),(10,11)], fill=C("aco", 5))
    d.polygon([(4,12),(0,8),(1,12),(0,16)], fill=C("agua", 2))      # cauda
    d.polygon([(12,6),(15,3),(16,6)], fill=C("agua", 3))            # barbatana
    d.point((17,10), fill=(16,18,26,255))                           # olho
    for x in range(9, 18, 3):
        d.line([(x,9),(x,15)], fill=C("aco", 2))
    return im


def item_anel_mestre():
    """Ametista grande num aro de ouro — exatamente o que a lore descreve."""
    im = Image.new("RGBA", (24, 24)); d = ImageDraw.Draw(im)
    OE, OU, OC = (138, 96, 16, 255), (232, 184, 46, 255), (255, 238, 156, 255)
    AE, AM, AC = (74, 32, 118, 255), (142, 72, 206, 255), (206, 164, 255, 255)
    d.ellipse([5, 9, 19, 22], fill=OE)                 # aro
    d.ellipse([7, 11, 17, 20], fill=(0, 0, 0, 0))
    d.ellipse([5, 9, 19, 21], fill=OU)
    d.ellipse([7, 11, 17, 19], fill=(0, 0, 0, 0))
    d.arc([5, 9, 19, 21], 200, 340, fill=OC, width=1)
    d.polygon([(12, 1), (18, 6), (16, 12), (8, 12), (6, 6)], fill=OE)   # engaste
    d.polygon([(12, 2), (17, 6), (15, 11), (9, 11), (7, 6)], fill=AE)
    d.polygon([(12, 3), (16, 6), (14, 10), (10, 10), (8, 6)], fill=AM)
    d.polygon([(12, 3), (16, 6), (12, 7)], fill=AC)
    d.polygon([(12, 3), (8, 6), (12, 7)], fill=(176, 118, 240, 255))
    d.point((11, 5), fill=(255, 255, 255, 235))
    return im


def item_coroa():
    """Diadema leve de ouro com uma pedra fria no centro — como diz a lore."""
    im = Image.new("RGBA", (24, 24)); d = ImageDraw.Draw(im)
    OE, OU, OC = (142, 100, 18, 255), (236, 188, 48, 255), (255, 240, 158, 255)
    d.arc([3, 6, 21, 22], 200, 340, fill=OE, width=4)
    d.arc([3, 5, 21, 21], 200, 340, fill=OU, width=3)
    d.arc([3, 5, 21, 21], 205, 335, fill=OC, width=1)
    for (x, y, h) in ((6, 10, 3), (12, 7, 5), (18, 10, 3)):      # pontas
        d.polygon([(x - 2, y + h), (x, y - 1), (x + 2, y + h)], fill=OU)
        d.polygon([(x - 1, y + h), (x, y), (x + 1, y + h)], fill=OC)
    d.polygon([(12, 9), (15, 12), (12, 16), (9, 12)], fill=(28, 72, 128, 255))
    d.polygon([(12, 10), (14, 12), (12, 15), (10, 12)], fill=(96, 176, 246, 255))
    d.polygon([(12, 10), (13, 12), (12, 13), (11, 12)], fill=(206, 238, 255, 255))
    return im




def item_minerio(cor_rampa, topo):
    im = em_caixa(gradar(ler("item/misc/misc_stone.png")), 24)
    d = ImageDraw.Draw(im)
    for (x, y) in ((8, 10), (14, 13), (10, 15), (16, 9), (6, 14)):
        d.rectangle([x, y, x + 2, y + 1], fill=C(cor_rampa, topo - 1))
        d.point((x, y), fill=C(cor_rampa, topo))
        d.point((x + 2, y + 1), fill=C(cor_rampa, max(0, topo - 3)))
    return im

def item_madeira():
    im = Image.new("RGBA", (24, 24)); d = ImageDraw.Draw(im)
    for i,(x,y) in enumerate(((3,8),(3,14),(9,11))):
        d.rectangle([x,y,x+12,y+4], fill=C("terra", 2))
        d.rectangle([x,y,x+12,y+1], fill=C("terra", 4))
        d.ellipse([x+11,y,x+14,y+4], fill=C("terra", 3))
        d.ellipse([x+12,y+1,x+13,y+3], fill=C("terra", 1))
    return im

# ------------------------------------------------------------------ BUILD
def construir():
    for sub in ("personagens", "monstros", "itens"):
        os.makedirs("%s/%s" % (DEST, sub), exist_ok=True)

    for nome, camadas in PERSONAGENS.items():
        im = gradar(compor(camadas))
        andar(im).save("%s/personagens/%s.png" % (DEST, nome))

    for nome, (rel, op, modo) in MONSTROS.items():
        im = ler(rel)
        if op:
            im = girar_matiz(im, op.get("giro", 0), op.get("sat", 1.0), op.get("luz", 1.0))
        im = gradar(im)
        if im.width != im.height:
            lado = max(im.width, im.height)
            im = em_caixa(im, lado)
        pulsar(im, modo).save("%s/monstros/%s.png" % (DEST, nome))

    for nome, (rel, op) in ITENS.items():
        im = ler(rel)
        if op:
            im = girar_matiz(im, op.get("giro", 0), op.get("sat", 1.0), op.get("luz", 1.0))
        em_caixa(gradar(im), 24).save("%s/itens/%s.png" % (DEST, nome))

    item_madeira().save("%s/itens/madeira.png" % DEST)
    item_coroa().save("%s/itens/capacete_coroa.png" % DEST)
    item_anel_mestre().save("%s/itens/anel_mestre.png" % DEST)
    item_peixe().save("%s/itens/peixe.png" % DEST)
    for nome, rampa, topo in (("minerio_cobre","sangue",4), ("minerio_ferro","aco",4),
                              ("minerio_ouro","ouro",5)):
        item_minerio(rampa, topo).save("%s/itens/%s.png" % (DEST, nome))
    print("personagens %d | monstros %d | itens %d" %
          (len(PERSONAGENS), len(MONSTROS), len(ITENS) + 5))

if __name__ == "__main__":
    construir()
