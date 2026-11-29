"""Gera a placa KiCad (sem trilhas) a partir de tools/netlist.py.
Uso: python3 tools/gen_pcb.py <pasta_saida>
Depois o roteamento e feito pelo Freerouting (ver tools/build_pcb.sh).
"""
import os, sys
import pcbnew
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from netlist import COMPONENTS, BOARD

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
FPLIB = "/usr/share/kicad/footprints"
LOCAL_LIB = os.path.join(OUT, "monstrinho.pretty")
MM = pcbnew.FromMM

def v(x, y):
    return pcbnew.VECTOR2I(MM(x), MM(y))

def make_esp32_fp(board):
    """Dois soquetes 1x15 com 25,4 mm entre fileiras (DevKit V1 30 pinos) + contorno do modulo."""
    fp = pcbnew.FOOTPRINT(board)
    fp.SetFPID(pcbnew.LIB_ID("monstrinho", "ESP32_DevKit_30p_Socket"))
    fp.SetReference("U1")
    fp.SetValue("ESP32_DevKit_30p")
    for i in range(30):
        col, row = (0, i) if i < 15 else (1, i - 15)
        pad = pcbnew.PAD(fp)
        pad.SetNumber(str(i + 1))
        pad.SetAttribute(pcbnew.PAD_ATTRIB_PTH)
        pad.SetShape(pcbnew.PAD_SHAPE_RECT if i in (0, 15) else pcbnew.PAD_SHAPE_CIRCLE)
        pad.SetSize(v(1.7, 1.7))
        pad.SetDrillSize(v(1.0, 1.0))
        pad.SetLayerSet(pad.PTHMask())
        pad.SetPos0(v(col * 25.4, row * 2.54)); pad.SetPosition(v(col * 25.4, row * 2.54))
        fp.Add(pad)
    # contorno do DevKit (28 x 51 mm), antena para cima
    x0, y0, x1, y1 = -1.9, -9.0, 27.3, 42.0
    for a, b in [((x0, y0), (x1, y0)), ((x1, y0), (x1, y1)), ((x1, y1), (x0, y1)), ((x0, y1), (x0, y0))]:
        s = pcbnew.FP_SHAPE(fp)
        s.SetShape(pcbnew.SHAPE_T_SEGMENT)
        s.SetLayer(pcbnew.F_SilkS)
        s.SetWidth(MM(0.15))
        s.SetStart0(v(*a)); s.SetEnd0(v(*b)); s.SetStart(v(*a)); s.SetEnd(v(*b))
        fp.Add(s)
    return fp

def main():
    path = os.path.join(OUT, "monstrinho.kicad_pcb")
    board = pcbnew.NewBoard(path)
    ds = board.GetDesignSettings()
    ds.SetCopperLayerCount(2)

    # classes de rede: energia mais larga

    netobjs = {}
    def net(name):
        if name not in netobjs:
            n = pcbnew.NETINFO_ITEM(board, name)
            board.Add(n)
            netobjs[name] = n
        return netobjs[name]

    if not os.path.isdir(LOCAL_LIB):
        pcbnew.FootprintLibCreate(LOCAL_LIB)

    for c in COMPONENTS:
        lib, name = c["fp"].split(":")
        if lib == "monstrinho":
            fp = make_esp32_fp(board)
        else:
            fp = pcbnew.FootprintLoad(os.path.join(FPLIB, lib + ".pretty"), name)
        fp.SetReference(c["ref"])
        fp.SetValue(c["value"])
        x, y, rot = c["pos"]
        fp.SetPosition(v(x, y))
        if rot:
            fp.SetOrientationDegrees(rot)
        if c["kind"] == "esp32":
            fp.Reference().SetPosition(v(x + 12.7, y + 22)); fp.Value().SetVisible(False)
        board.Add(fp)
        if lib == "monstrinho":
            pcbnew.FootprintSave(LOCAL_LIB, fp)
        for num, pname, nname in c["pins"]:
            for pad in fp.Pads():
                if pad.GetNumber() == num and nname:
                    pad.SetNet(net(nname))
        if c.get("silk"):
            t = pcbnew.PCB_TEXT(board)
            t.SetText(c["silk"])
            t.SetLayer(pcbnew.F_SilkS)
            t.SetTextSize(v(1.0, 1.0)); t.SetTextThickness(MM(0.15))
            if c["kind"] == "esp32":
                t.SetPosition(v(x + 12.7, y + 18))
            elif c["kind"] == "servo":
                t.SetPosition(v(x, y + 7.5))
            elif c["ref"].startswith("J") and x < 105:
                n = len(c["pins"])
                t.SetTextAngleDegrees(90)
                t.SetPosition(v(x - 2.4, y + (n - 1) * 1.27))
            else:
                t.SetPosition(v(x, y - 4.2))
            board.Add(t)

    # contorno da placa
    b = BOARD
    pts = [(b["x0"], b["y0"]), (b["x1"], b["y0"]), (b["x1"], b["y1"]), (b["x0"], b["y1"])]
    for i in range(4):
        s = pcbnew.PCB_SHAPE(board)
        s.SetShape(pcbnew.SHAPE_T_SEGMENT)
        s.SetLayer(pcbnew.Edge_Cuts)
        s.SetWidth(MM(0.1))
        s.SetStart(v(*pts[i])); s.SetEnd(v(*pts[(i + 1) % 4]))
        board.Add(s)
    for i, (hx, hy) in enumerate(b["holes"]):
        h = pcbnew.FootprintLoad(os.path.join(FPLIB, "MountingHole.pretty"), "MountingHole_3.2mm_M3")
        h.SetPosition(v(hx, hy)); h.SetReference(f"H{i + 1}"); h.Reference().SetVisible(False); board.Add(h)

    # titulo / versao
    t = pcbnew.PCB_TEXT(board)
    t.SetText("MONSTRINHO v0.1")
    t.SetLayer(pcbnew.B_SilkS); t.SetMirrored(True)
    t.SetTextSize(v(2, 2)); t.SetTextThickness(MM(0.3))
    t.SetPosition(v((b["x0"] + b["x1"]) / 2, b["y1"] - 4))
    board.Add(t)

    board.BuildListOfNets()
    pcbnew.SaveBoard(path, board)
    write_project(path.replace(".kicad_pcb", ".kicad_pro"))
    print("ok", path)

def write_project(pro):
    """Classes de rede ficam no arquivo de projeto no KiCad 7."""
    import json
    nc = lambda name, tw, cl, vd, vdr: {"name": name, "track_width": tw, "clearance": cl, "via_diameter": vd,
        "via_drill": vdr, "microvia_diameter": 0.3, "microvia_drill": 0.1, "diff_pair_width": 0.2,
        "diff_pair_gap": 0.25, "diff_pair_via_gap": 0.25, "bus_width": 12, "wire_width": 6,
        "line_style": 0, "pcb_color": "rgba(0, 0, 0, 0.000)", "schematic_color": "rgba(0, 0, 0, 0.000)"}
    data = {"meta": {"filename": os.path.basename(pro), "version": 1},
            "net_settings": {"classes": [nc("Default", 0.3, 0.2, 0.8, 0.4), nc("Energia", 0.8, 0.25, 1.0, 0.5)],
                             "meta": {"version": 3},
                             "netclass_patterns": [{"netclass": "Energia", "pattern": n} for n in ("+5V", "GND", "VBAT")]},
            "board": {"design_settings": {"rules": {"min_clearance": 0.2, "min_track_width": 0.25}}}}
    json.dump(data, open(pro, "w"), indent=2)

main()
