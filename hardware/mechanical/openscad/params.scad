// =====================================================================
//  Monstrinho v0.1 - parametros mecanicos (mm)
//  Mude aqui e rode tools/build_mech.sh para regerar STL, SVG/DXF e renders.
// =====================================================================

VERSION = "v0.1.0";
$fn = 48;

// ---------- material de corte a laser ----------
T      = 3.0;    // espessura do MDF (meça a sua chapa! MDF "3 mm" costuma ter 2,7-3,2)
KERF   = 0.12;   // largura do feixe do laser CO2 (compensa encaixes)
FIT    = 0.0;    // folga extra nos encaixes (+ = mais folgado)

// ---------- corpo (caixa de MDF) - medidas externas ----------
BX = 100;   // largura (esquerda-direita)
BY = 76;    // profundidade (frente-tras)
BZ = 80;    // altura

// ---------- servo SG90 ----------
SG_L   = 22.5;   // comprimento do corpo
SG_W   = 12.2;   // largura
SG_H   = 22.7;   // altura do corpo (sem o eixo)
SG_TAB_Z   = 15.9;  // altura da base das abas de fixacao
SG_TAB_T   = 2.5;   // espessura das abas
SG_TAB_L   = 32.2;  // comprimento total com abas
SG_HOLE_D  = 27.5;  // distancia entre furos das abas
SG_SHAFT_X = 5.5;   // deslocamento do eixo em relacao ao centro do corpo
SG_HORN_Z  = 27.0;  // altura (a partir da base do servo) onde o braco do servo assenta
SG_CUT_CLR = 0.3;   // folga do recorte do servo

// braco (horn) de 1 lado e de 2 lados que vem com o SG90
HORN1_L = 19;  HORN_W = 6.0;  HORN_T = 1.8;  HORN_HUB_D = 7.2;
HORN2_L = 34;

// ---------- eletronica ----------
PCB_X = 85;  PCB_Y = 56;  PCB_T = 1.6;
PCB_HOLES = [[3.5, 3.5], [81.5, 3.5], [3.5, 52.5], [81.5, 52.5]];   // relativo ao canto da placa
PCB_STANDOFF = 25;     // altura dos espacadores (deixa a bateria passar por baixo)
ESP_USB_X = 27.9;      // centro do USB do ESP32 a partir da borda esquerda da PCB
BAT_HOLDER = [77, 21, 18];
BTN_SW = 12.0;  BTN_CAP_D = 11.5;  BTN_H = 7.3;   // botao tatil 12x12 com capa redonda
BTN_X = [-17, 0, 17];  BTN_Z = 15;
ROCKER_CUT = [13, 19];       // chave gangorra KCD11
TP4056 = [28, 17.5, 4];      // modulo TP4056 USB-C
MT3608 = [36, 17, 6];
SPK_D = 40;  SPK_Z = 50;      // alto-falante 40 mm, altura do centro na frente

// ---------- cabeca (impressa) ----------
HX = 90;  HY = 72;  HZ = 78;   // medidas externas
HW = 2.4;                      // parede
EYE_DX = 19;  EYE_Z = 52;      // centro dos olhos
EYE_WIN = [24, 14];            // janela visivel do OLED
OLED_PCB = [27.6, 27.8, 1.2];  OLED_GLASS = [26.7, 19.3, 1.6];  OLED_GLASS_DZ = -1.6; // vidro um pouco abaixo do centro da placa
JAW_W = 40;  JAW_H = 22;  JAW_HINGE = [18, 12];   // dobradica: (distancia da face externa, altura)

// ---------- pescoco ----------
COLLAR_OD = 72;  COLLAR_ID = 50;
NECK_GAP = 0.6;
NECK_BOSS_D = 44;  NECK_BOSS_H = 7.5;   // P-12: ergue a cabeca para a boca abrir sem bater no colar
WIRE_R = 19;  WIRE_D = 10;     // furo de passagem dos fios (raio a partir do eixo)

// ---------- bracos ----------
ARM_L = 55;  ARM_W = 16;  ARM_D = 14;

// ---------- fixadores ----------
M2_PILOT = 1.7;  M2_CLEAR = 2.3;
M3_PILOT = 2.6;  M3_CLEAR = 3.3;

// ---------- cores (renders e manual) ----------
C_MDF = [0.82, 0.68, 0.48];
C_SKIN = [0.45, 0.72, 0.38];
C_HAIR = [0.12, 0.12, 0.12];
C_GREY = [0.55, 0.55, 0.58];
C_SERVO = [0.15, 0.35, 0.85];
C_PCB = [0.1, 0.45, 0.2];
C_NEW = [1.0, 0.55, 0.0];     // destaque da peca nova em cada passo do manual
