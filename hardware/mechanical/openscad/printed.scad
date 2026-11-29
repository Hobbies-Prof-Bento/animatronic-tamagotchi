// =====================================================================
//  Monstrinho v0.1 - PECAS IMPRESSAS (Bambu P1S, PLA ou PETG, bico 0.4)
//  Exportar:  openscad -D 'part="P-01"' -o P-01.stl printed.scad
//  Cada peca ja sai na orientacao de impressao (sem suporte).
// =====================================================================
include <layout.scad>
use <sg90.scad>

part = "";

// ---------------- cabeca: coordenadas (origem no centro da base da cabeca) ----------------
FY = -HY / 2;                 // face frontal externa
FYI = FY + HW;                // face frontal interna
JS = [FY + JAW_HINGE[0], JAW_HINGE[1]];              // eixo da boca (y, z)
JS_XB = -HX / 2 + HW + 0.8;                          // base do servo da boca (x)
COL = [HX / 2 - HW - 3.2, HY / 2 - HW - 3.2];        // colunas de parafuso
LENS_T = 3;  LENS_RECESS = 1;
EYE_STACK = (LENS_T - LENS_RECESS) + OLED_GLASS[2] + OLED_PCB[2];
EYE_BOSSES = [[0, EYE_Z], [-EYE_DX, EYE_Z - 19], [EYE_DX, EYE_Z - 19]];   // (x, z) dos parafusos da trava dos olhos
NOTCH = [JAW_W / 2 + 0.3, FY + 12];                  // recorte da base para a boca abrir

// servo da boca: local (lx, ly, lz) do sg90 -> cabeca
JAW_SERVO_M = [[0, 0, 1, JS_XB], [-1, 0, 0, JS[0] + SG_SHAFT_X], [0, -1, 0, JS[1]]];

module rbox(s, r) {   // caixa com arestas verticais arredondadas, base em z=0, centrada em xy
    hull() for (x = [-1, 1], y = [-1, 1]) translate([x * (s[0] / 2 - r), y * (s[1] / 2 - r), 0]) cylinder(r = r, h = s[2]);
}

// P-01 casca da cabeca (Frankenstein)
module head_shell() {
    difference() {
        union() {
            difference() {
                rbox([HX, HY, HZ], 6);
                translate([0, 0, -1]) rbox([HX - 2 * HW, HY - 2 * HW, HZ - HW + 1], 6 - HW);
            }
            // colunas de parafuso nos cantos
            for (x = [-1, 1], y = [-1, 1]) translate([x * COL[0], y * COL[1], 3]) cylinder(d = 8, h = HZ - 3);
            // ressaltos que seguram a trava dos olhos (chanfro de 45 graus p/ imprimir de cabeca p/ baixo)
            for (b = EYE_BOSSES) translate([b[0], FYI, b[1]])
                hull() { translate([-3, 0, -3]) cube([6, EYE_STACK, 6]); translate([-3, 0, 3]) cube([6, 0.01, EYE_STACK]); }
            // sobrancelha pesada (topo inclinado = imprime sem suporte)
            translate([0, FY, EYE_Z + EYE_WIN[1] / 2 + 3])
                hull() { translate([-38, -3, 0]) cube([76, 3, 3]); translate([-38, 0, 0]) cube([76, 0.01, 6]); }
            // franja de cabelo em zigue-zague
            fringe();
            // parafusos do pescoco (formato gota p/ imprimir sem suporte)
            for (s = [-1, 1]) translate([s * HX / 2, 4, 12]) mirror([s < 0 ? 1 : 0, 0, 0]) rotate([0, 90, 0]) neck_bolt();
        }
        // olhos: janela + rebaixo da lente
        for (s = [-1, 1]) translate([s * EYE_DX, FY, EYE_Z]) {
            translate([0, 0, 0]) cube([EYE_WIN[0], 10, EYE_WIN[1]], center = true);
            translate([0, HW - LENS_RECESS + 5, 0]) cube([EYE_WIN[0] + 6.4, 10, EYE_WIN[1] + 6.4], center = true);
        }
        // boca
        translate([-JAW_W / 2, FY - 1, -1]) cube([JAW_W, HW + 2, JAW_H + 1]);
        // acesso da chave de fenda ao parafuso central do servo do pescoco (fechado pelo P-13)
        translate([0, 0, HZ - HW - 1]) cylinder(d = 8, h = HW + 2);
        // furos piloto M2 nas colunas
        for (x = [-1, 1], y = [-1, 1]) translate([x * COL[0], y * COL[1], -1]) cylinder(d = M2_PILOT, h = 14);
        for (b = EYE_BOSSES) translate([b[0], FYI - 0.6, b[1]]) rotate([-90, 0, 0]) cylinder(d = M2_PILOT, h = EYE_STACK + 2);
        // cicatriz com pontos na testa
        translate([12, FY + 0.5, HZ - 13]) rotate([0, -20, 0]) {
            cube([26, 1.6, 1.2], center = true);
            for (x = [-10 : 5 : 10]) translate([x, 0, 0]) cube([1.2, 1.6, 6], center = true);
        }
    }
}
module fringe() for (i = [-5 : 5]) translate([i * 8, FY, HZ])
    hull() { translate([-4, -1.6, -0.01]) cube([8, 1.6, 0.01]); translate([0, -1.6, -9 - (abs(i) % 2) * 3]) cube([0.01, 1.6, 0.01]); }

module neck_bolt() {   // eixo ao longo de +z, saindo da parede
    hull() { cylinder(d = 9, h = 5); translate([-6.5, 0, 0]) cylinder(d = 0.1, h = 5); }
    translate([0, 0, 5]) hull() { cylinder(d = 11, h = 3, $fn = 6); translate([-7.5, 0, 0]) cylinder(d = 0.1, h = 3); }
}

// P-02 base da cabeca: liga no servo do pescoco, segura o servo da boca
module head_base() {
    difference() {
        union() {
            translate([0, 0, 1.5]) cube([HX - 2 * HW - 0.6, HY - 2 * HW - 0.6, 3], center = true);
            // suporte do servo da boca (lado esquerdo)
            multmatrix(JAW_SERVO_M) difference() {
                translate([-SG_TAB_L / 2 - 3, -(JS[1] - 3) - 0.01 + 0, SG_TAB_Z + SG_TAB_T]) cube([SG_TAB_L + 6, JS[1] - 3 + 9, 3]);
                translate([0, 0, -1]) linear_extrude(50) sg90_cut2d();
            }
            // reforco do suporte
            translate([JS_XB + SG_TAB_Z + SG_TAB_T + 3, JS[0] + SG_SHAFT_X - 16, 3]) cube([4.5, 2.5, 12]);
            translate([JS_XB + SG_TAB_Z + SG_TAB_T + 3, JS[0] + SG_SHAFT_X + 13.5, 3]) cube([4.5, 2.5, 12]);
            // suporte do eixo da boca (lado direito)
            translate([13.6, JS[0] - 5, 0]) cube([4, 10, JS[1] + 5]);
            translate([13.6, JS[0], JS[1]]) rotate([0, 90, 0]) cylinder(d = 10, h = 4);
        }
        // recorte para a boca abrir
        translate([-NOTCH[0], FY - 1, -1]) cube([2 * NOTCH[0], NOTCH[1] - FY + 1, 10]);
        translate([-13.4, FY - 1, -1]) cube([26.8, JS[0] + 3 - FY + 1, 10]);      // folga dos bracos da boca
        // acesso ao parafuso central do servo, parafusos do pescoco P-12 e fenda dos fios
        cylinder(d = 6, h = 10, center = true);
        for (p = NECK_SCREWS) translate([p[0], p[1], -1]) { cylinder(d = M2_CLEAR, h = 10); translate([0, 0, 1.4]) cylinder(d1 = M2_CLEAR, d2 = 4.5, h = 1.7); }
        wire_slot();
        // parafusos nas colunas da cabeca
        for (x = [-1, 1], y = [-1, 1]) translate([x * COL[0], y * COL[1], -1]) { cylinder(d = M2_CLEAR, h = 10); cylinder(d1 = 4.5, d2 = M2_CLEAR, h = 1.8); }
        // furo do parafuso-eixo M3 da boca
        translate([10, JS[0], JS[1]]) rotate([0, 90, 0]) cylinder(d = M3_PILOT, h = 20);
    }
}

module wire_slot() for (a = [25 : 5 : 150]) hull() {
    translate(WIRE_R * [cos(a), sin(a)]) cylinder(d = WIRE_D + 1, h = 30, center = true);
    translate(WIRE_R * [cos(a + 5), sin(a + 5)]) cylinder(d = WIRE_D + 1, h = 30, center = true);
}

// P-12 pescoco: liga o braco duplo do servo a base da cabeca. Coordenadas da cabeca (fica abaixo de z=0)
module neck_boss() {
    difference() {
        translate([0, 0, -NECK_BOSS_H]) cylinder(d = NECK_BOSS_D, h = NECK_BOSS_H, $fn = 96);
        translate([0, 0, -NECK_BOSS_H - 0.01]) horn2_pocket();
        for (s = [-1, 1]) translate([s * (HORN2_L / 2 - 2.5), 0, -NECK_BOSS_H - 1]) cylinder(d = 1.5, h = 6);
        cylinder(d = 6, h = 30, center = true);
        for (p = NECK_SCREWS) translate([p[0], p[1], -NECK_BOSS_H + 0.8]) cylinder(d = M2_PILOT, h = 10);
        wire_slot();
    }
}

// P-03 boca (mandibula). Posicao fechada, coordenadas da cabeca.
module jaw() {
    difference() {
        union() {
            // frente
            translate([-JAW_W / 2 + 0.4, FY, 0.3]) cube([JAW_W - 0.8, 3, JAW_H - 0.7]);
            // bracos ate a dobradica (o esquerdo recebe o braco do servo e se estende para tras)
            for (x = [-13, 9]) hull() {
                translate([x, JS[0], JS[1]]) rotate([0, 90, 0]) cylinder(d = 10, h = 4);
                translate([x, FY + 2, 2]) cube([4, 1.2, JAW_H - 4]);
            }
            hull() for (y = [JS[0], JS[0] + HORN1_L]) translate([-13, y, JS[1]]) rotate([0, 90, 0]) cylinder(d = 9, h = 4);
        }
        // bolso do braco do servo (aponta para tras)
        translate([-13 - 0.01, JS[0], JS[1]]) rotate([0, 90, 0]) rotate([0, 0, 90]) horn1_pocket();
        translate([-13 + 1, JS[0], JS[1]]) rotate([0, 90, 0]) cylinder(d = 2.2, h = 10);
        translate([8, JS[0], JS[1]]) rotate([0, 90, 0]) cylinder(d = M3_CLEAR + 0.2, h = 6);
        // boca costurada (relevo negativo)
        translate([0, FY - 0.01, 10]) {
            cube([30, 1.2, 1.4], center = true);
            for (x = [-12 : 4 : 12]) translate([x, 0, 0]) cube([1.2, 1.2, 6], center = true);
        }
    }
}

// P-04 trava dos olhos
module eye_clamp() {
    difference() {
        translate([-34, FYI + EYE_STACK, EYE_Z - 23]) cube([68, 2.5, 33]);
        for (s = [-1, 1]) translate([s * EYE_DX, FYI + EYE_STACK - 1, EYE_Z - 1]) cube([18, 6, 14], center = true);
        for (b = EYE_BOSSES) translate([b[0], FYI, b[1]]) rotate([-90, 0, 0]) cylinder(d = M2_CLEAR, h = 20);
    }
}

// P-05 colar do pescoco (em cima da tampa, em volta do servo)
module collar() {
    difference() {
        cylinder(d = COLLAR_OD, h = COLLAR_H, $fn = 96);
        translate([0, 0, -1]) cylinder(d = COLLAR_ID, h = COLLAR_H + 2, $fn = 96);
        for (a = [45 : 90 : 315]) translate((COLLAR_OD + COLLAR_ID) / 4 * [cos(a), sin(a), 0]) translate([0, 0, -1]) cylinder(d = M2_PILOT, h = COLLAR_H - 0.6);
    }
}

// P-06/P-07 braco. Local: eixo do servo na origem, face do bolso em x=0, braco para baixo (-z), espessura em +x
module arm() {
    difference() {
        union() {
            color(C_SKIN) {
                rotate([0, 90, 0]) cylinder(d = 18, h = 8);
                translate([0, -7, -42]) cube([8, 14, 42]);
            }
            color(C_HAIR) translate([0, -8.5, -44]) cube([8, 17, 5]);             // punho da manga
            color(C_SKIN) hull() {                                                 // mao
                translate([0, -6.5, -56]) cube([8, 13, 12]);
                translate([1, -5.5, -60]) cube([7, 11, 2]);
            }
        }
        translate([-0.01, 0, 0]) rotate([0, 90, 0]) horn1_pocket();
        for (y = [-3.3, 0, 3.3]) translate([-1, y - 0.5, -61]) cube([10, 1, 6]);   // dedos
        rotate([0, 90, 0]) cylinder(d = 2.2, h = 20);
    }
}

// P-08 suporte dos botoes (atras da frente). Local: face que encosta na frente em y=0, centro em x=0, z=BTN_Z
module btn_bracket() {
    difference() {
        translate([-37, 0, BTN_Z - 8]) cube([74, 8, 16]);
        for (x = BTN_X) translate([x, -0.01, BTN_Z]) {
            translate([-6.15, 0, -6.15]) cube([12.3, 6.3, 12.3]);
            translate([-7, 0, -3.5]) cube([14, 20, 7]);                         // passagem das perninhas
        }
        for (s = [-1, 1]) translate([s * 30, -1, BTN_Z]) rotate([-90, 0, 0]) cylinder(d = M2_PILOT, h = 7);
    }
}

// P-09 berco de energia (TP4056 + MT3608), coordenadas do corpo, apoiado na base
module power_cradle() {
    y0 = T + IY - TP4056[0];
    difference() {
        union() {
            translate([TP_X0 - 1.5, y0, T]) cube([MT_X0 + MT3608[0] + 1.5 - (TP_X0 - 1.5), T + IY - y0, 2]);
            // paredinhas
            translate([TP_X0 - 1.5, y0, T]) cube([1.5, TP4056[0], 4.5]);
            translate([TP_X0 + TP4056[1], y0, T]) cube([1.5, TP4056[0], 4.5]);
            translate([MT_X0 - 1.5, T + IY - MT3608[1] - 1.5, T]) cube([MT3608[0] + 3, 1.5, 4.5]);
        }
        for (p = P09_SCREWS) translate([p[0], p[1], 0]) cylinder(d = M3_CLEAR, h = 20);
    }
}

// P-10 espacador da PCB
module standoff() difference() { cylinder(d = 7, h = PCB_STANDOFF); translate([0, 0, -1]) cylinder(d = M3_PILOT, h = PCB_STANDOFF + 2); }

// P-11 anel do alto-falante. Local: face que encosta na frente em z=0
module spk_ring() {
    difference() {
        cylinder(d = SPK_D + 12, h = 4, $fn = 96);
        translate([0, 0, -1]) cylinder(d = SPK_D - 8, h = 6, $fn = 96);
        translate([0, 0, -0.01]) cylinder(d = SPK_D + 0.6, h = 1.8, $fn = 96);
        for (a = [90 : 120 : 330]) translate((SPK_D / 2 + 3) * [cos(a), sin(a), 0]) translate([0, 0, -1]) cylinder(d = M2_PILOT, h = 4.4);
    }
}

// P-13 tampinha do topo da cabeca (fecha o furo de acesso). Local: face de cima da cabeca em z=0
module roof_plug() {
    cylinder(d = 13, h = 1.2);
    translate([0, 0, -HW]) cylinder(d = 7.7, h = HW + 0.01);
    translate([0, 0, -HW - 1]) cylinder(d1 = 7.2, d2 = 8.4, h = 1);   // trava de encaixe
}

// ---------------- exportacao na orientacao de impressao ----------------
if (part == "P-01") translate([0, 0, HZ]) rotate([180, 0, 0]) head_shell();        // topo na mesa
else if (part == "P-02") head_base();
else if (part == "P-03") translate([0, 0, -FY]) rotate([90, 0, 0]) jaw();          // em pe, frente na mesa
else if (part == "P-04") rotate([90, 0, 0]) translate([0, -(FYI + EYE_STACK), 0]) eye_clamp();
else if (part == "P-05") collar();
else if (part == "P-06") rotate([0, -90, 0]) translate([8, 0, 0]) mirror([1, 0, 0]) arm();    // bolso para cima
else if (part == "P-07") rotate([0, -90, 0]) translate([8, 0, 0]) mirror([1, 0, 0]) arm();    // igual ao P-06
else if (part == "P-08") rotate([-90, 0, 0]) translate([0, -8, 0]) btn_bracket();
else if (part == "P-09") translate([0, 0, -T]) power_cradle();
else if (part == "P-10") for (i = [0 : 3]) translate([i * 10, 0, 0]) standoff();
else if (part == "P-11") spk_ring();
else if (part == "P-12") translate([0, 0, NECK_BOSS_H]) neck_boss();
else if (part == "P-13") translate([0, 0, 1.2]) rotate([180, 0, 0]) roof_plug();
