#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png (820x460) da demo real.

Estilo: painel de azulejos portugueses — grade de azulejos em
azul-cobalto sobre branco, rejunte à vista, serifada. Sem gradientes
nem efeitos.
"""
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
LARG, ALT = 820, 460
FUNDO = (247, 243, 232)
BRANCO = (253, 252, 248)
COBALTO = (29, 78, 137)
ESCURO = (20, 54, 94)
REJUNTE = (216, 210, 196)
TINTA = (34, 48, 63)
# incidência do plano de Fano, para a faixa de azulejos do topo
FANO = [[1, 1, 0, 1, 0, 0, 0], [0, 1, 1, 0, 1, 0, 0],
        [0, 0, 1, 1, 0, 1, 0], [0, 0, 0, 1, 1, 0, 1],
        [1, 0, 0, 0, 1, 1, 0], [0, 1, 0, 0, 0, 1, 1],
        [1, 0, 1, 0, 0, 0, 1]]


def fonte(tamanho, negrito=False, mono=False):
    if mono:
        nomes = ["/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
                 "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]
    elif negrito:
        nomes = ["/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf",
                 "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]
    else:
        nomes = ["/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf",
                 "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]
    for nome in nomes:
        try:
            return ImageFont.truetype(nome, tamanho)
        except OSError:
            continue
    return ImageFont.load_default()


def faixa(d):
    # duas fileiras de azulejos do Fano, rejunte entre eles
    lado, passo = 17, 20
    x0 = (LARG - (7 * passo - 3)) // 2
    for i in range(2):
        for j in range(7):
            cor = COBALTO if FANO[i][j] else BRANCO
            x, y = x0 + j * passo, 28 + i * passo
            d.rectangle([x, y, x + lado, y + lado], fill=cor,
                        outline=REJUNTE, width=2)


def quadro(linhas, destaque=None):
    img = Image.new("RGB", (LARG, ALT), FUNDO)
    d = ImageDraw.Draw(img)
    d.rectangle([12, 12, LARG - 13, ALT - 13], outline=COBALTO, width=3)
    d.rectangle([20, 20, LARG - 21, ALT - 21], outline=COBALTO, width=1)
    faixa(d)
    d.text((LARG // 2, 86), "ARA 382 · DESENHOS COMBINATÓRIOS EM UIUA",
           font=fonte(16, negrito=True), fill=ESCURO, anchor="mm")
    d.line([56, 102, LARG - 56, 102], fill=REJUNTE, width=2)
    y = 116
    for i, linha in enumerate(linhas):
        painel = linha.startswith("PAINEL")
        cor = COBALTO if (painel or i == destaque) else TINTA
        f = fonte(14, negrito=painel, mono=not painel)
        d.text((52, y), linha.replace("■", "█").replace("□", "░"),
               font=f, fill=cor)
        y += 21
        if y > ALT - 52:
            break
    d.text((LARG // 2, ALT - 34), "Cada par, exatamente um azulejo",
           font=fonte(14), fill=COBALTO, anchor="mm")
    return img


def main():
    demo = subprocess.run([str(RAIZ / "bin" / "ara382"), "demo"],
                          capture_output=True, text=True, check=True).stdout
    linhas = [l for l in demo.splitlines() if l.strip()]
    # print.png: primeiro painel (Fano em azulejos)
    quadro(linhas[:15]).save(RAIZ / "assets" / "print.png")
    # demo.gif: painéis revelando as linhas, ~15 s no total
    paginas = [linhas[i:i + 14] for i in range(0, len(linhas), 14)]
    quadros = []
    for pagina in paginas:
        for corte in range(2, len(pagina) + 1, 2):
            quadros.append(quadro(pagina[:corte], destaque=corte - 1))
        quadros.append(quadro(pagina))
    duracao = max(300, 15000 // len(quadros))
    quadros[0].save(RAIZ / "assets" / "demo.gif", save_all=True,
                    append_images=quadros[1:], duration=duracao, loop=0)
    print(f"{len(quadros)} quadros, {duracao} ms cada, "
          f"total {len(quadros) * duracao / 1000:.1f} s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
