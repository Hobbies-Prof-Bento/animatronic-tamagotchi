// =====================================================================
//  Monstrinho v0.1 - MONTAGEM COMPLETA (renders, manual e conferencia de colisao)
//  STEP: mostra as pecas ate o passo STEP; a peca nova do passo fica laranja.
//  STEP = 99 -> montagem completa colorida.
// =====================================================================
include <layout.scad>
use <sg90.scad>
use <body_laser.scad>
use <printed.scad>

STEP = 99;
VIEW = "all";           // all | body | head  (cabeca separada nos passos da cabeca)
PAN = 0;  JAW_A = 0;  ARM_L = 0;  ARM_R = 0;   // angulos (graus)
EXPLODE = 0;            // afasta a peca nova (mm) para o manual

FY = -HY / 2;  FYI = FY + HW;
JS = [FY + JAW_HINGE[0], JAW_HINGE[1]];
JS_XB = -HX / 2 + HW + 0.8;
JAW_SERVO_M = [[0, 0, 1, JS_XB], [-1, 0, 0, JS[0] + SG_SHAFT_X], [0, -1, 0, JS[1]]];
LENS_T = 3;  LENS_RECESS = 1;

// cor conforme o passo
module st(n, c) {
    if (STEP >= n) {
        if (STEP == n && STEP != 99) color(C_NEW) children();
        else color(c) children();
    }
}
module ex(n, v) { translate(STEP == n ? EXPLODE * v : [0, 0, 0]) children(); }

module panel_x(y) translate([0, y + T, 0]) rotate([90, 0, 0]) linear_extrude(T) children();
module panel_y(x) translate([x, 0, 0]) multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0]]) linear_extrude(T) children();

// ---------- eletronica simplificada ----------
module pcb_assy() {
    translate([PCB_X0 + PCB_X / 2, PCB_Y0 + PCB_Y / 2, PCB_Z0]) rotate([0, 0, 180]) translate([-PCB_X / 2, -PCB_Y / 2, 0]) {
        color(C_PCB) difference() { cube([PCB_X, PCB_Y, PCB_T]); for (h = PCB_HOLES) translate([h[0], h[1], -1]) cylinder(d = 3.2, h = 5); }
        color("black") translate([13.3, 0.1, PCB_T]) cube([29.2, 51, 8.5]);                         // soquetes + ESP32
        color([0.15, 0.15, 0.2]) translate([13.3, 0.1, PCB_T + 8.5]) cube([29.2, 51, 1.6]);
        color("silver") translate([20.5, 8, PCB_T + 10.1]) cube([16, 18, 3]);
        color("silver") translate([24, 46, PCB_T + 10.1]) cube([8, 6, 3]);                           // USB
        color([0.5, 0.1, 0.6]) translate([51, 3, PCB_T]) cube([18, 20, 10]);                          // MAX98357A
        color("black") for (x = [50, 57, 63, 70]) translate([x, 42, PCB_T]) cube([2.5, 8, 8.5]);     // conectores servo
    }
}
module battery() {
    translate([BAT_POS[0], BAT_POS[1], T]) {
        color([0.1, 0.1, 0.1]) translate([-BAT_HOLDER[0] / 2, -BAT_HOLDER[1] / 2, 0]) difference() { cube(BAT_HOLDER); translate([2, 2, 2]) cube(BAT_HOLDER - [4, 4, 0]); }
        color([0.2, 0.5, 0.9]) translate([-32.5, 0, 10]) rotate([0, 90, 0]) cylinder(d = 18.4, h = 65);
    }
}
module power_mods() {
    color([0.1, 0.3, 0.7]) translate([TP_X0, T + IY - TP4056[0], T + 2]) cube([TP4056[1], TP4056[0], 1.6]);
    color("silver") translate([TP_X0 + TP4056[1] / 2 - 4.5, T + IY - 7, T + 3.6]) cube([9, 7, 3.2]);
    color([0.1, 0.3, 0.7]) translate([MT_X0, T + IY - MT3608[1], T + 2]) cube([MT3608[0], MT3608[1], 1.6]);
    color([0.2, 0.2, 0.2]) translate([MT_X0 + 10, T + IY - 12, T + 3.6]) cube([8, 8, 4]);
}
module speaker() translate([BX / 2, T, SPK_Z]) rotate([-90, 0, 0]) {
    color([0.2, 0.2, 0.2]) cylinder(d = SPK_D, h = 1.8);
    color("silver") translate([0, 0, 1.8]) cylinder(d = 26, h = 10);
}
module buttons() for (x = BTN_X) translate([BX / 2 + x, T, BTN_Z]) {
    color("black") translate([-6, 2.8, -6]) cube([12, 3.5, 12]);
    color("red") rotate([90, 0, 0]) translate([0, 0, -2.8]) cylinder(d = BTN_CAP_D, h = 7.3);
}
module rocker() color("black") translate([ROCKER[0] - 6.5, BY - T - 18, ROCKER[1] - 9.5]) cube([13, 18 + T + 4, 19]);
module oleds() for (s = [-1, 1]) translate([s * EYE_DX, FYI + LENS_T - LENS_RECESS, EYE_Z]) {
    color([0.05, 0.05, 0.1]) translate([-OLED_GLASS[0] / 2, 0, -OLED_GLASS[1] / 2 + OLED_GLASS_DZ]) cube([OLED_GLASS[0], OLED_GLASS[2], OLED_GLASS[1]]);
    color([0.1, 0.2, 0.6]) translate([-OLED_PCB[0] / 2, OLED_GLASS[2], -OLED_PCB[1] / 2]) cube([OLED_PCB[0], OLED_PCB[2], OLED_PCB[1]]);
    color("gold") for (i = [0 : 3]) translate([-3.81 + i * 2.54, OLED_GLASS[2], OLED_PCB[1] / 2 - 2]) cube([0.6, 8, 0.6]);
}
module eye_glow() for (s = [-1, 1]) color([0.75, 0.95, 1.0]) translate([s * EYE_DX, FYI - LENS_RECESS - 0.05, EYE_Z]) rotate([90, 0, 0]) linear_extrude(0.1) offset(2.5) square([12, 5], center = true);
module lenses() for (s = [-1, 1]) translate([s * EYE_DX, FYI - LENS_RECESS + LENS_T / 2, EYE_Z]) cube([EYE_WIN[0] + 6, LENS_T, EYE_WIN[1] + 6], center = true);

// ---------- corpo ----------
module body(first = 1) {
    s = first;
    st(s, C_MDF) linear_extrude(T) p_base();
    st(s, "white") for (i = [0 : 3]) translate([pcb_hole(i)[0], pcb_hole(i)[1], T]) standoff();
    st(s, "white") battery();
    st(s + 1, "white") ex(s + 1, [0, 0, 1]) power_cradle();
    if (STEP >= s + 1) ex(s + 1, [0, 0, 1]) power_mods();
    st(s + 2, C_MDF) ex(s + 2, [0, -1, 0]) panel_x(0) p_frente();
    if (STEP >= s + 2) color([0.25, 0.15, 0.08]) ex(s + 2, [0, -1, 0]) translate([0, -0.05, 0]) rotate([90, 0, 0]) linear_extrude(0.1, center = true) p_frente_grav();
    st(s + 2, "white") ex(s + 2, [0, -1, 0]) translate([BX / 2, T, SPK_Z]) rotate([-90, 0, 0]) spk_ring();
    st(s + 2, "white") ex(s + 2, [0, -1, 0]) translate([BX / 2, T, 0]) btn_bracket();
    if (STEP >= s + 2) ex(s + 2, [0, -1, 0]) { speaker(); buttons(); }
    st(s + 3, C_MDF) ex(s + 3, [-1, 0, 0]) panel_y(0) p_lateral(-1);
    st(s + 3, C_MDF) ex(s + 3, [1, 0, 0]) panel_y(BX - T) p_lateral(1);
    if (STEP >= s + 3) {
        ex(s + 3, [-1, 0, 0]) multmatrix([[0, 0, -1, T + SG_TAB_Z + SG_TAB_T], [1, 0, 0, BY / 2 - SG_SHAFT_X], [0, -1, 0, SHOULDER_Z]]) sg90();
        ex(s + 3, [1, 0, 0]) multmatrix([[0, 0, 1, BX - T - SG_TAB_Z - SG_TAB_T], [1, 0, 0, BY / 2 - SG_SHAFT_X], [0, 1, 0, SHOULDER_Z]]) sg90();
    }
    if (STEP >= s + 4) ex(s + 4, [0, 0, 1]) pcb_assy();
    st(s + 5, C_MDF) ex(s + 5, [0, 1, 0]) panel_x(BY - T) p_costas();
    if (STEP >= s + 5) ex(s + 5, [0, 1, 0]) rocker();
    st(s + 6, C_MDF) ex(s + 6, [0, 0, 1]) translate([0, 0, BZ - T]) linear_extrude(T) p_tampa();
    if (STEP >= s + 6) ex(s + 6, [0, 0, 1]) translate([BX / 2 - SG_SHAFT_X, BY / 2, PAN_SERVO_Z]) sg90();
    st(s + 7, "white") ex(s + 7, [0, 0, 1]) translate([BX / 2, BY / 2, BZ]) collar();
}

// ---------- cabeca (coordenadas da cabeca) ----------
module head(first = 9) {
    s = first;
    st(s, [0.08, 0.08, 0.1]) ex(s, [0, 1, 0]) lenses();
    if (STEP >= s + 1) ex(s + 1, [0, 1, 0]) eye_glow();
    if (STEP >= s + 1) ex(s + 1, [0, 1, 0]) oleds();
    st(s + 2, C_GREY) ex(s + 2, [0, 1, 0]) eye_clamp();
    if (STEP >= s) {
        st(VIEW == "headclose" ? STEP : s - 1, C_SKIN) if (VIEW == "head" && STEP <= s + 2) intersection() { head_shell(); translate([-60, -60, -1]) cube([120, 60 - 12, 100]); } else head_shell();
        if (!(VIEW == "head" && STEP <= s + 2) && VIEW != "headclose") color(C_HAIR) { translate([0, 0, HZ - 9.9]) rbox([HX + 0.3, HY + 0.3, 10], 6.15); translate([0, -0.05, 0]) fringe(); }
    }
    // base da cabeca com servo e boca (subconjunto)
    translate(VIEW == "headclose" ? [0, 0, -EXPLODE] : [0, 0, 0]) ex(s + 3, [0, 0, -1]) head_base_assy(s + 3);
}
module head_base_assy(s) {
    st(s, C_GREY) head_base();
    st(s, C_GREY) ex(s, [0, 0, -1]) neck_boss();
    if (STEP >= s) ex(s, [0, 0, -1]) translate([0, 0, -NECK_BOSS_H]) horn2();
    if (STEP >= s) ex(s, [-1, 0, 0]) multmatrix(JAW_SERVO_M) { sg90(); translate([SG_SHAFT_X, 0, SG_HORN_Z]) rotate([0, 0, 180]) horn1(); }
    st(s + 1, C_SKIN) ex(s + 1, [0, -1, 0]) translate([0, JS[0], JS[1]]) rotate([JAW_A, 0, 0]) translate([0, -JS[0], -JS[1]]) jaw();
}

module full() {
    body(1);
    translate([BX / 2, BY / 2, HEAD_Z0]) ex(14, [0, 0, 1]) rotate([0, 0, PAN]) {
        if (STEP >= 14) head(9);
        if (STEP >= 14) st(14, C_HAIR) translate([0, 0, HZ + (STEP == 14 ? EXPLODE : 0)]) roof_plug();

    }
    st(15, C_SKIN) ex(15, [-1, 0, 0]) translate([-ARM_SEAT, BY / 2, SHOULDER_Z]) rotate([-ARM_L, 0, 0]) mirror([1, 0, 0]) arm();
    st(15, C_SKIN) ex(15, [1, 0, 0]) translate([BX + ARM_SEAT, BY / 2, SHOULDER_Z]) rotate([-ARM_R, 0, 0]) arm();
}

if (VIEW == "head" || VIEW == "headclose") head(9);
else if (VIEW == "headbase") head_base_assy(12);
else if (VIEW == "body") body(1);
else full();
