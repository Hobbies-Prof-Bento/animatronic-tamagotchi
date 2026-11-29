// =====================================================================
//  Monstrinho v0.1 - CORPO em MDF cortado a laser (caixa com encaixes "finger joint")
//  Exportar uma peca:  openscad -D 'part="frente"' -o frente.svg body_laser.scad
//  part = base | tampa | frente | costas | lateral_e | lateral_d | lente   (cut)
//         frente_grav | base_grav                                          (gravacao)
//         "" -> mostra todas lado a lado
// =====================================================================
include <params.scad>
use <sg90.scad>

part = "";

include <layout.scad>

// ---------- encaixes ----------
function nf(L) = 2 * floor(L / 24) + 1;   // numero impar de dedos (~11 mm)

module fingers(L, type) {   // borda ao longo de x em y=0, corta para dentro (y>0)
    n = nf(L); s = L / n;
    for (i = [0 : n - 1])
        if ((type == "M" && i % 2 == 1) || (type == "F" && i % 2 == 0))
            translate([i * s - (i == 0 ? 1 : 0), -1])
                square([s + ((i == 0 || i == n - 1) ? 1 : 0), T + 1]);
}

// e = [baixo, direita, cima, esquerda]
module panel(W, H, e) {
    difference() {
        square([W, H]);
        fingers(W, e[0]);
        translate([0, H]) mirror([0, 1]) fingers(W, e[2]);
        multmatrix([[0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0]]) fingers(H, e[3]);
        multmatrix([[0, -1, 0, W], [1, 0, 0, 0], [0, 0, 1, 0]]) fingers(H, e[1]);
    }
}

module kerf() { offset(delta = KERF / 2 - FIT / 2) children(); }

module rrect(s, r = 1.5) { offset(r) offset(-r) square(s, center = true); }

// ---------- pecas ----------
module p_base() kerf() difference() {
    panel(BX, BY, ["F", "F", "F", "F"]);
    for (i = [0 : 3]) translate(pcb_hole(i)) circle(d = M3_CLEAR);
    for (s = [-1, 1]) translate([BAT_POS[0] + s * 31, BAT_POS[1]]) circle(d = M3_CLEAR);     // suporte bateria
    for (p = P09_SCREWS) translate(p) circle(d = M3_CLEAR);   // berco de energia P-09
    translate([BX / 2, BY / 2]) circle(d = 8);   // furo para puxar fios / passar dedo
}
module p_tampa() kerf() difference() {
    panel(BX, BY, ["F", "F", "F", "F"]);
    translate([SHAFT_TOP[0] - SG_SHAFT_X, SHAFT_TOP[1]]) sg90_cut2d();
    translate([SHAFT_TOP[0], SHAFT_TOP[1] + WIRE_R]) circle(d = WIRE_D);
    for (a = [45 : 90 : 315]) translate(SHAFT_TOP + (COLLAR_OD + COLLAR_ID) / 4 * [cos(a), sin(a)]) circle(d = M2_CLEAR);
}
module p_frente() kerf() difference() {
    panel(BX, BZ, ["M", "M", "M", "M"]);
    // grade do alto-falante
    translate([BX / 2, SPK_Z]) {
        for (i = [-6 : 6], j = [-6 : 6]) {
            p = [i * 4.2 + (j % 2) * 2.1, j * 3.64];
            if (norm(p) < SPK_D / 2 - 5) translate(p) circle(d = 2.6, $fn = 16);
        }
        for (a = [90 : 120 : 330]) translate((SPK_D / 2 + 3) * [cos(a), sin(a)]) circle(d = M2_CLEAR);
    }
    for (x = BTN_X) translate([BX / 2 + x, BTN_Z]) circle(d = BTN_CAP_D + 1);
    for (s = [-1, 1]) translate([BX / 2 + s * 30, BTN_Z]) circle(d = M2_CLEAR);
}
module p_frente_grav() {
    translate([BX / 2, 30]) text("MONSTRINHO", size = 5.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    for (i = [0 : 2]) translate([BX / 2 + BTN_X[i], BTN_Z + 9.5]) text(["A", "B", "C"][i], size = 3.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}
module p_costas() kerf() difference() {
    panel(BX, BZ, ["M", "M", "M", "M"]);
    translate(ESP_USB) rrect([13, 9]);
    translate(TP_USB) rrect([11, 5.5], 1.2);
    translate(ROCKER) square(ROCKER_CUT, center = true);
}
module p_lateral(side) kerf() difference() {
    panel(BY, BZ, ["M", "F", "M", "F"]);
    translate([BY / 2 - SG_SHAFT_X, SHOULDER_Z]) sg90_cut2d();
}
module p_base_grav() {
    translate([BX / 2, BY - 14]) text(str("MONSTRINHO ", VERSION), size = 4, font = "Liberation Sans", halign = "center", valign = "center");
}
// lente de acrilico fume para os olhos (2x)
module p_lente() kerf() rrect([EYE_WIN[0] + 6, EYE_WIN[1] + 6], 2);

module show_all() {
    translate([0, 0]) p_base();
    translate([BX + 5, 0]) p_tampa();
    translate([0, BY + 5]) p_frente();
    translate([BX + 5, BY + 5]) p_costas();
    translate([0, BY + BZ + 10]) p_lateral(-1);
    translate([BY + 5, BY + BZ + 10]) p_lateral(1);
    translate([2 * BY + 25, BY + BZ + 25]) p_lente();
}

if (part == "base") p_base();
else if (part == "tampa") p_tampa();
else if (part == "frente") p_frente();
else if (part == "frente_grav") p_frente_grav();
else if (part == "costas") p_costas();
else if (part == "lateral_e") p_lateral(-1);
else if (part == "lateral_d") p_lateral(1);
else if (part == "base_grav") p_base_grav();
else if (part == "lente") p_lente();
else show_all();
