// Servo SG90: modelo para visualizacao e recortes de fixacao.
// Sistema local: base do corpo em z=0, corpo centrado em x/y, EIXO em (SG_SHAFT_X, 0), apontando +z.
include <params.scad>

module sg90(col = C_SERVO) {
    color(col) {
        translate([-SG_L/2, -SG_W/2, 0]) cube([SG_L, SG_W, SG_H]);
        translate([-SG_TAB_L/2, -SG_W/2, SG_TAB_Z]) difference() {
            cube([SG_TAB_L, SG_W, SG_TAB_T]);
            for (s = [-1, 1]) translate([SG_TAB_L/2 + s * SG_HOLE_D/2, SG_W/2, -1]) cylinder(d = 2, h = 5);
        }
        translate([SG_SHAFT_X, 0, SG_H]) cylinder(d = 11.8, h = 4);
        translate([SG_SHAFT_X - 8, 0, SG_H]) cylinder(d = 5, h = 4);
    }
    color("white") translate([SG_SHAFT_X, 0, SG_H + 4]) cylinder(d = 4.8, h = 3.2);
    color([0.4, 0.25, 0.1]) translate([-SG_L/2 - 4, -1.5, 3]) cube([4, 3, 1.5]);   // cabo
}

// braco de 1 lado, com o cubo no eixo (z=0 na face de baixo)
module horn1(col = "white") {
    color(col) hull() {
        cylinder(d = HORN_HUB_D, h = HORN_T);
        translate([HORN1_L - 2.5, 0, 0]) cylinder(d = 4, h = HORN_T);
    }
}
module horn2(col = "white") {
    color(col) hull() {
        translate([-HORN2_L/2 + 2.5, 0, 0]) cylinder(d = 4, h = HORN_T);
        translate([HORN2_L/2 - 2.5, 0, 0]) cylinder(d = 4, h = HORN_T);
        cylinder(d = HORN_HUB_D, h = HORN_T);
    }
}

// Recorte 2D na chapa para o corpo do servo passar, centrado no CORPO, comprimento ao longo de x
module sg90_cut2d(screws = true) {
    square([SG_L + SG_CUT_CLR * 2, SG_W + SG_CUT_CLR * 2], center = true);
    if (screws) for (s = [-1, 1]) translate([s * SG_HOLE_D/2, 0]) circle(d = M2_PILOT);
}

// Bolso para encaixar o braco (horn) numa peca impressa, a partir de z=0 para cima
module horn1_pocket(depth = HORN_T + 0.3) {
    hull() {
        cylinder(d = HORN_HUB_D + 0.5, h = depth);
        translate([HORN1_L - 2.5, 0, 0]) cylinder(d = 4.5, h = depth);
    }
    cylinder(d = 5.5, h = 20, center = true);   // folga do parafuso central
}
module horn2_pocket(depth = HORN_T + 0.3) {
    hull() {
        for (s = [-1, 1]) translate([s * (HORN2_L/2 - 2.5), 0, 0]) cylinder(d = 4.5, h = depth);
        cylinder(d = HORN_HUB_D + 0.5, h = depth);
    }
    cylinder(d = 5.5, h = 20, center = true);
}
