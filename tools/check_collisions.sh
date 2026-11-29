#!/usr/bin/env bash
# Confere colisoes entre pecas (intersecao no OpenSCAD). "OK" = sem intersecao.
# Resultados com volume ZERO (faces encostadas, ex.: peca apoiada na base) aparecem como
# "CONTATO" quando a caixa da intersecao tem espessura < 0.05 mm em algum eixo.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; O="$ROOT/hardware/mechanical/openscad"; W="$(mktemp -d)"
check() {
cat > "$W/$1.scad" <<S
include <$O/layout.scad>
use <$O/sg90.scad>
use <$O/body_laser.scad>
use <$O/printed.scad>
use <$O/assembly.scad>
FY = -HY / 2;  FYI = FY + HW; JS = [FY + JAW_HINGE[0], JAW_HINGE[1]]; JS_XB = -HX / 2 + HW + 0.8;
JAW_SERVO_M = [[0, 0, 1, JS_XB], [-1, 0, 0, JS[0] + SG_SHAFT_X], [0, -1, 0, JS[1]]];
module jawr(a) translate([0, JS[0], JS[1]]) rotate([a, 0, 0]) translate([0, -JS[0], -JS[1]]) jaw();
module jservo() multmatrix(JAW_SERVO_M) { sg90(); translate([SG_SHAFT_X, 0, SG_HORN_Z]) rotate([0, 0, 180]) horn1(); }
module walls() { panel_y(0) p_lateral(-1); panel_y(BX - T) p_lateral(1); linear_extrude(T) p_base(); panel_x(0) p_frente(); panel_x(BY - T) p_costas(); translate([0, 0, BZ - T]) linear_extrude(T) p_tampa(); }
module neck() { translate([BX / 2, BY / 2, BZ]) collar(); translate([0, 0, BZ - T]) linear_extrude(T) p_tampa(); translate([BX / 2 - SG_SHAFT_X, BY / 2, PAN_SERVO_Z]) sg90(); }
intersection() { $2; $3; }
S
  r=$(openscad -o "$W/$1.stl" "$W/$1.scad" 2>&1)
  if echo "$r" | grep -q "empty"; then echo "OK       $1"; return; fi
  python3 - "$W/$1.stl" "$1" <<'P'
import sys
v=[list(map(float,l.split()[1:])) for l in open(sys.argv[1]) if l.strip().startswith("vertex")]
ext=[max(c)-min(c) for c in zip(*v)]
print(("CONTATO  " if min(ext) < 0.05 else "COLISAO  ")+sys.argv[2]+"  (dimensoes %.2f x %.2f x %.2f mm)"%tuple(ext))
P
}
for a in 0 15 30; do
  check boca${a}_casca "jawr($a)" "head_shell()" &
  check boca${a}_base "jawr($a)" "head_base()" &
  check boca${a}_servo "jawr($a)" "jservo()" &
  check boca${a}_pescoco "translate([BX / 2, BY / 2, HEAD_Z0]) jawr($a)" "neck()" &
  wait
done
check servo_boca_base "jservo()" "head_base()" &
check servo_boca_casca "jservo()" "head_shell()" &
check olhos_casca "oleds()" "head_shell()" &
check trava_casca "eye_clamp()" "head_shell()" &
check olhos_trava "oleds()" "eye_clamp()" &
check pescoco_boca "neck_boss()" "union(){jawr(0); jawr(30); jservo();}" &
wait
for p in -60 0 60; do check cabeca_pan$p "translate([BX / 2, BY / 2, HEAD_Z0]) rotate([0, 0, $p]) union(){head_shell(); head_base(); neck_boss(); jawr(30);}" "neck()" & done
for a in -30 0 60 120; do check braco$a "translate([-ARM_SEAT, BY / 2, SHOULDER_Z]) rotate([-$a, 0, 0]) mirror([1, 0, 0]) arm()" "walls()" & done
wait
INT="union(){ pcb_assy(); battery(); power_cradle(); power_mods(); speaker(); buttons(); rocker(); translate([BX / 2, T, SPK_Z]) rotate([-90, 0, 0]) spk_ring(); translate([BX / 2, T, 0]) btn_bracket(); }"
SERV="union(){ multmatrix([[0, 0, -1, T + SG_TAB_Z + SG_TAB_T], [1, 0, 0, BY / 2 - SG_SHAFT_X], [0, -1, 0, SHOULDER_Z]]) sg90(); multmatrix([[0, 0, 1, BX - T - SG_TAB_Z - SG_TAB_T], [1, 0, 0, BY / 2 - SG_SHAFT_X], [0, 1, 0, SHOULDER_Z]]) sg90(); translate([BX / 2 - SG_SHAFT_X, BY / 2, PAN_SERVO_Z]) sg90(); }"
check servos_eletronica "$SERV" "$INT" &
check pcb_resto "pcb_assy()" "union(){battery(); power_cradle(); power_mods(); speaker(); buttons(); rocker(); for (i = [0 : 3]) translate([pcb_hole(i)[0], pcb_hole(i)[1], T]) standoff();}" &
check berco_bateria "union(){power_cradle(); power_mods();}" "union(){battery(); for (i = [0 : 3]) translate([pcb_hole(i)[0], pcb_hole(i)[1], T]) standoff();}" &
check anel_suporte_botoes "translate([BX / 2, T, SPK_Z]) rotate([-90, 0, 0]) spk_ring()" "translate([BX / 2, T, 0]) btn_bracket()" &
for it in "pcb_assy()" "battery()" "power_cradle()" "speaker()" "translate([BX / 2, T, SPK_Z]) rotate([-90, 0, 0]) spk_ring()" "translate([BX / 2, T, 0]) btn_bracket()"; do
  check "paredes_$(echo "$it" | tr -dc 'a-z_' | tail -c 14)" "$it" "walls()" &
done
wait
rm -rf "$W"
