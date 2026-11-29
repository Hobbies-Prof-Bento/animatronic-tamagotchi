#!/usr/bin/env bash
# Gera STL (impressao), SVG/DXF (laser) e renders a partir de hardware/mechanical/openscad.
# Requer OpenSCAD 2021+ (e xvfb-run para os renders em servidor sem tela).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCAD="$ROOT/hardware/mechanical/openscad"
STL="$ROOT/hardware/mechanical/stl"; LSVG="$ROOT/hardware/laser/svg"; LDXF="$ROOT/hardware/laser/dxf"
TMP="$(mktemp -d)"; mkdir -p "$STL" "$LSVG" "$LDXF" "$TMP/pecas"
declare -A NAMES=([P-01]=cabeca [P-02]=base-da-cabeca [P-03]=boca [P-04]=trava-dos-olhos [P-05]=colar-do-pescoco
  [P-06]=braco-esquerdo [P-07]=braco-direito [P-08]=suporte-dos-botoes [P-09]=berco-de-energia
  [P-10]=espacadores-pcb-4x [P-11]=anel-do-alto-falante [P-12]=pescoco [P-13]=tampinha-do-topo)
for P in "${!NAMES[@]}"; do
  openscad -q -D "part=\"$P\"" -o "$STL/$P-${NAMES[$P]}.stl" "$SCAD/printed.scad" &
done
for p in base tampa frente costas lateral_e lateral_d lente frente_grav base_grav; do
  openscad -q -D "part=\"$p\"" -o "$TMP/pecas/$p.svg" "$SCAD/body_laser.scad" &
  openscad -q -D "part=\"$p\"" -o "$LDXF/L-$p.dxf" "$SCAD/body_laser.scad" &
done
wait
python3 "$ROOT/tools/compose_laser.py" "$TMP/pecas" "$LSVG"
rm -rf "$TMP"
echo "pronto: $STL  $LSVG  $LDXF"
