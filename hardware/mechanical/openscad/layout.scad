// Posicoes compartilhadas entre laser, pecas impressas e montagem.
include <params.scad>

// ---------- posicoes internas (coordenadas do corpo: x p/ direita, y p/ tras, z p/ cima) ----------
IX = BX - 2 * T;  IY = BY - 2 * T;
PCB_X0 = T + (IX - PCB_X) / 2;            // canto esquerdo-frontal da PCB
PCB_Y0 = T + IY - 2 - PCB_Y;              // 2 mm da parede de tras
PCB_Z0 = T + PCB_STANDOFF;
function pcb_hole(i) = [PCB_X0 + PCB_HOLES[i][0], PCB_Y0 + PCB_HOLES[i][1]];
// PCB montada girada 180 graus: o USB do ESP32 fica virado para TRAS
ESP_USB = [PCB_X0 + (PCB_X - ESP_USB_X), PCB_Z0 + PCB_T + 8.5 + 1.6 + 1.6];
TP_X0   = T + 13;   MT_X0 = T + 40;   // TP4056 (comprimento p/ tras, USB-C na parede) e MT3608 (comprimento em x)
P09_SCREWS = [[T + 35.5, T + IY - 22], [T + 35.5, T + IY - 6]];   // parafusos do berco de energia (x, y)
TP_USB  = [TP_X0 + TP4056[1] / 2, T + 2 + 1.6 + 1.6];    // (x, z) do USB-C na parede de tras
BAT_POS = [BX / 2, T + 31];                              // centro do suporte da bateria (entre os espacadores)
ROCKER  = [BX / 2 + 18, BZ - 18];
SHOULDER_Z = BZ - 20;
SHAFT_TOP = [BX / 2, BY / 2];                            // eixo do servo da cabeca


// alturas no eixo da cabeca
PAN_SERVO_Z = BZ - T - SG_TAB_Z - SG_TAB_T;     // base do servo da cabeca (pendurado sob a tampa)
HORN_SEAT_Z = PAN_SERVO_Z + SG_HORN_Z;          // onde o braco do servo assenta
HEAD_Z0     = HORN_SEAT_Z + NECK_BOSS_H;         // face de baixo da cabeca (em cima do P-12)
COLLAR_H    = HORN_SEAT_Z - NECK_GAP - BZ;
NECK_SCREWS = [for (a = [200, 270, 340]) 12 * [cos(a), sin(a)]];
ARM_SEAT    = SG_HORN_Z - SG_TAB_Z - SG_TAB_T - T;  // distancia do braco ate a face externa da lateral
