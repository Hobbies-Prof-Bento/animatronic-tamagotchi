"""Gera o esquema eletrico KiCad 7 (.kicad_sch) a partir de tools/netlist.py.
Cada pino recebe um rotulo com o nome da rede: o desenho fica limpo e sempre igual a PCB.
Uso: python3 tools/gen_sch.py <pasta_saida>
"""
import os, sys, uuid
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from netlist import COMPONENTS, OFFBOARD

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
U = lambda: str(uuid.uuid4())
ROOT = U()
P = 2.54
F = '(effects (font (size 1.27 1.27)))'
FH = '(effects (font (size 1.27 1.27)) hide)'

PLACE = {"U1": (190.5, 127.0), "U2": (317.5, 63.5), "J1": (317.5, 106.68), "J2": (317.5, 134.62),
         "J3": (304.8, 182.88), "J4": (304.8, 208.28), "J5": (365.76, 182.88), "J6": (365.76, 208.28),
         "J7": (88.9, 60.96), "J8": (88.9, 96.52), "J9": (88.9, 127.0), "C1": (88.9, 172.72),
         "R1": (88.9, 210.82), "R2": (88.9, 231.14), "C2": (88.9, 251.46)}

def layout(c):
    """Retorna largura (meia) e lista de (num, nome, rede, lado, y_lib)."""
    pins = c["pins"]
    if c["kind"] == "esp32":
        left, right = pins[:15], pins[15:]
        w = 12.7
        out = [(n, nm, net, "L", (7 - i) * P) for i, (n, nm, net) in enumerate(left)]
        out += [(n, nm, net, "R", (7 - i) * P) for i, (n, nm, net) in enumerate(right)]
        return w, 20.32, out
    if c["kind"] == "passive":
        return 2.54, 2.54, [(pins[0][0], pins[0][1], pins[0][2], "L", 0), (pins[1][0], pins[1][1], pins[1][2], "R", 0)]
    n = len(pins)
    top = (n - 1) / 2 * P   # multiplo de 1,27: continua na grade
    out = [(num, nm, net, "L", top - i * P) for i, (num, nm, net) in enumerate(pins)]
    return 7.62, top + P, out

def lib_symbol(c):
    w, h, pins = layout(c)
    name = c["ref"]
    s = [f'(symbol "monstrinho:{name}" (in_bom yes) (on_board yes)',
         f'(property "Reference" "{c["ref"][0]}" (at 0 {h + 1.27} 0) {F})',
         f'(property "Value" "{c["value"]}" (at 0 {-h - 1.27} 0) {F})',
         f'(property "Footprint" "{c["fp"]}" (at 0 0 0) {FH})',
         f'(property "Datasheet" "" (at 0 0 0) {FH})',
         f'(symbol "{name}_0_1" (rectangle (start {-w} {h}) (end {w} {-h}) (stroke (width 0.254) (type default)) (fill (type background))))',
         f'(symbol "{name}_1_1"']
    hide_names = c["kind"] == "passive"
    for num, nm, net, side, y in pins:
        x, ang = (-w - P, 0) if side == "L" else (w + P, 180)
        s.append(f'(pin passive line (at {x} {y} {ang}) (length {P}) (name "{nm}" {FH if hide_names else F}) (number "{num}" {F}))')
    s.append('))')
    return "\n".join(s), w, h, pins

def main():
    libs, body = [], []
    for c in COMPONENTS:
        sym, w, h, pins = lib_symbol(c)
        libs.append(sym)
        X, Y = PLACE[c["ref"]]
        body.append(f'(symbol (lib_id "monstrinho:{c["ref"]}") (at {X} {Y} 0) (unit 1) (in_bom yes) (on_board yes) (dnp no) (uuid {U()})\n'
                    f'  (property "Reference" "{c["ref"]}" (at {X} {Y - h - 1.27} 0) {F})\n'
                    f'  (property "Value" "{c["value"]}" (at {X} {Y + h + 1.27} 0) {F})\n'
                    f'  (property "Footprint" "{c["fp"]}" (at {X} {Y} 0) {FH})\n'
                    f'  (property "Datasheet" "" (at {X} {Y} 0) {FH})\n'
                    + "".join(f'  (pin "{p[0]}" (uuid {U()}))\n' for p in pins) +
                    f'  (instances (project "monstrinho" (path "/{ROOT}" (reference "{c["ref"]}") (unit 1)))))')
        for num, nm, net, side, y in pins:
            px = X + (-w - P if side == "L" else w + P)
            py = Y - y
            if not net:
                body.append(f'(no_connect (at {px} {py}) (uuid {U()}))')
                continue
            ex = px - 5.08 if side == "L" else px + 5.08
            body.append(f'(wire (pts (xy {px} {py}) (xy {ex} {py})) (stroke (width 0) (type default)) (uuid {U()}))')
            ang, just = (180, "right") if side == "L" else (0, "left")
            body.append(f'(label "{net}" (at {ex} {py} {ang}) (fields_autoplaced) (effects (font (size 1.27 1.27)) (justify {just} bottom)) (uuid {U()}))')

    notes = ["FORA DA PLACA (fios nas duas versoes):"] + [f"- {a}  ->  {b}  ({cor})" for a, b, cor, _ in OFFBOARD]
    notes += ["", "Bateria 18650 -> TP4056 (carga USB-C) -> chave -> MT3608 (ajustar 5,1 V) -> J9.",
              "BAT+ vem depois da chave: o divisor R1/R2 nao descarrega a bateria com o bicho desligado.",
              "Servos: pino 1 = GND (fio marrom), 2 = 5V (vermelho), 3 = sinal (laranja).",
              "OLED: os dois no endereco 0x3C, cada um no seu barramento I2C (nao precisa mexer no modulo)."]
    body.append('(text "' + "\\n".join(notes) + f'" (at 160.02 205.74 0) (effects (font (size 1.524 1.524)) (justify left bottom)) (uuid {U()}))')

    sch = ['(kicad_sch (version 20230121) (generator eeschema)', f'(uuid {ROOT})', '(paper "A3")',
           '(title_block (title "Monstrinho - Esquema eletrico") (date "2026-11-28") (rev "0.1.0") (comment 1 "Gerado por tools/gen_sch.py a partir de tools/netlist.py"))',
           '(lib_symbols', *libs, ')', *body, '(sheet_instances (path "/" (page "1")))', ')']
    path = os.path.join(OUT, "monstrinho.kicad_sch")
    open(path, "w").write("\n".join(sch))
    print("ok", path)

main()
