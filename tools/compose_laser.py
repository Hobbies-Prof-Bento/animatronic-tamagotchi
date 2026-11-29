"""Monta as chapas de corte a laser (SVG em mm) a partir dos SVG de cada peca gerados pelo OpenSCAD.
Vermelho (contorno, sem preenchimento) = CORTE.  Preto (preenchido) = GRAVACAO raster.
Uso: python3 tools/compose_laser.py <pasta_svg_pecas> <pasta_saida>
"""
import os, re, sys
SRC, OUT = sys.argv[1], sys.argv[2]

def load(name):
    s = open(os.path.join(SRC, name + ".svg")).read()
    vb = [float(v) for v in re.search(r'viewBox="([^"]+)"', s).group(1).split()]
    paths = re.findall(r'<path d="([^"]+)"', s, re.S)
    return vb, paths

def group(name, x, y, ref=None, cut=True):
    vb, paths = load(name)
    rvb = load(ref)[0] if ref else vb
    style = 'fill="none" stroke="#ff0000" stroke-width="0.1"' if cut else 'fill="#000000" stroke="none"'
    return "".join(f'<path transform="translate({x - rvb[0]:.3f},{y - rvb[1]:.3f})" d="{p}" {style}/>' for p in paths), rvb

def sheet(fname, W, H, items, title):
    body = []
    for it in items:
        g, _ = group(*it[:3], **it[3]) if len(it) > 3 else group(*it)
        body.append(g)
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}mm" height="{H}mm" viewBox="0 0 {W} {H}">'
           f'<title>{title}</title><rect x="0" y="0" width="{W}" height="{H}" fill="none" stroke="#0000ff" stroke-width="0.1" stroke-dasharray="2,2"/>'
           + "".join(body) + "</svg>")
    open(os.path.join(OUT, fname), "w").write(svg)

def kit_items(ox, oy):
    sz = {n: load(n)[0][2:] for n in ["base", "tampa", "frente", "costas", "lateral_e", "lateral_d"]}
    g = 5
    c1 = ox; c2 = ox + max(sz["base"][0], sz["frente"][0], sz["lateral_e"][0]) + g
    y1 = oy; y2 = y1 + sz["base"][1] + g; y3 = y2 + sz["frente"][1] + g
    return [("base", c1, y1), ("base_grav", c1, y1, {"ref": "base", "cut": False}),
            ("tampa", c2, y1),
            ("frente", c1, y2), ("frente_grav", c1, y2, {"ref": "frente", "cut": False}),
            ("costas", c2, y2),
            ("lateral_e", c1, y3), ("lateral_d", c2, y3)], y3 + sz["lateral_e"][1]

os.makedirs(OUT, exist_ok=True)
items, h1 = kit_items(5, 5)
sheet("chapa-mdf3mm-1-kit.svg", 400, 600, items, "Monstrinho - MDF 3 mm - 1 kit")
items2, _ = kit_items(5, h1 + 10)
sheet("chapa-mdf3mm-2-kits.svg", 400, 600, items + items2, "Monstrinho - MDF 3 mm - 2 kits por chapa 400x600")
sheet("chapa-acrilico3mm-lentes.svg", 75, 30, [("lente", 5, 5), ("lente", 40, 5)], "Monstrinho - lentes dos olhos - acrilico fume 3 mm")
print("chapas ok")
