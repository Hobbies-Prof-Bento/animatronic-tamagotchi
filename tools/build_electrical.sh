#!/usr/bin/env bash
# Gera esquema, PCB roteada, Gerbers/furos e PDFs a partir de tools/netlist.py.
# Requer KiCad 7 (kicad-cli + modulo python pcbnew) e as bibliotecas de footprints padrao.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/hardware/electrical/pcb/kicad"
WORK="$(mktemp -d)"
python3 "$ROOT/tools/gen_pcb.py" "$WORK"
python3 "$ROOT/tools/route_pcb.py" "$WORK"
python3 "$ROOT/tools/gen_sch.py" "$WORK"
cat > "$WORK/fp-lib-table" <<'T'
(fp_lib_table
  (lib (name "monstrinho")(type "KiCad")(uri "${KIPRJMOD}/monstrinho.pretty")(options "")(descr "Footprints do projeto"))
)
T
mkdir -p "$OUT" "$ROOT/hardware/electrical/pcb/gerbers" "$ROOT/hardware/electrical/schematic"
cp -r "$WORK"/monstrinho.kicad_pcb "$WORK"/monstrinho.kicad_pro "$WORK"/monstrinho.kicad_sch "$WORK"/fp-lib-table "$WORK"/monstrinho.pretty "$OUT/"
G="$ROOT/hardware/electrical/pcb/gerbers"
kicad-cli pcb export gerbers -l F.Cu,B.Cu,F.Paste,B.Paste,F.SilkS,B.SilkS,F.Mask,B.Mask,Edge.Cuts -o "$G/" "$OUT/monstrinho.kicad_pcb"
kicad-cli pcb export drill --format excellon --excellon-separate-th -o "$G/" "$OUT/monstrinho.kicad_pcb"
(cd "$G" && rm -f ../monstrinho-gerbers.zip && zip -q ../monstrinho-gerbers.zip *)
kicad-cli sch export pdf -o "$ROOT/hardware/electrical/schematic/monstrinho-esquema.pdf" "$OUT/monstrinho.kicad_sch"
kicad-cli sch export svg -o "$ROOT/hardware/electrical/schematic/" "$OUT/monstrinho.kicad_sch"
kicad-cli pcb export pdf -l F.Cu,F.SilkS,Edge.Cuts -o "$ROOT/hardware/electrical/pcb/monstrinho-pcb-frente.pdf" "$OUT/monstrinho.kicad_pcb"
kicad-cli pcb export pdf -l B.Cu,Edge.Cuts -o "$ROOT/hardware/electrical/pcb/monstrinho-pcb-verso.pdf" "$OUT/monstrinho.kicad_pcb"
python3 - "$OUT/monstrinho.kicad_pcb" "$ROOT/hardware/electrical/pcb/drc.txt" <<'PY'
import sys, pcbnew
b = pcbnew.LoadBoard(sys.argv[1])
pcbnew.WriteDRCReport(b, sys.argv[2], pcbnew.EDA_UNITS_MILLIMETRES, True)
PY
rm -rf "$WORK"
echo "pronto: $OUT"
