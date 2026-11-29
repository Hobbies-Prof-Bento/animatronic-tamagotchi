"""Fonte unica das ligacoes eletricas do Monstrinho v0.1.

Esquema (KiCad), PCB e tabela de fiacao da versao sem PCB sao gerados daqui,
entao os tres sempre concordam. Mudou uma ligacao? Mude aqui e rode tools/build_all.sh.
"""

# Pinagem do ESP32 DevKit V1 (DOIT, 30 pinos), vista de cima, antena para cima, USB para baixo.
ESP32_LEFT = ["EN", "VP/36", "VN/39", "D34", "D35", "D32", "D33", "D25", "D26", "D27", "D14", "D12", "D13", "GND", "VIN"]
ESP32_RIGHT = ["D23", "D22", "TX0", "RX0", "D21", "D19", "D18", "D5", "D17", "D16", "D4", "D2", "D15", "GND", "3V3"]

ESP32_NETS = {
    "D35": "VBAT_ADC", "D32": "TOUCH_HEAD", "D33": "TOUCH_BELLY",
    "D25": "I2S_LRC", "D26": "I2S_BCLK", "D27": "I2S_DIN",
    "D14": "SRV_JAW", "D13": "SRV_PAN", "GND": "GND", "VIN": "+5V",
    "D23": "BTN_A", "D22": "SCL_L", "D21": "SDA_L", "D19": "SCL_R", "D18": "SDA_R",
    "D5": "BTN_B", "D17": "SRV_ARM_R", "D16": "SRV_ARM_L", "D4": "BTN_C", "3V3": "+3V3",
}

# Grade de 1,27 mm (meio passo de 2,54) usada no posicionamento e no roteador.
GRID, GX0, GY0 = 1.27, 95.0, 100.0
def g(i): return round(GX0 + i * GRID, 3)
def h(j): return round(GY0 + j * GRID, 3)

# Cada componente: ref, valor, footprint, lista de (numero, nome, rede ou None), posicao PCB (x, y, rot), legenda.
def esp32_pins():
    pins = []
    for i, n in enumerate(ESP32_LEFT):
        pins.append((str(i + 1), n, ESP32_NETS.get(n)))
    for i, n in enumerate(ESP32_RIGHT):
        pins.append((str(i + 16), n, ESP32_NETS.get(n)))
    return pins

COMPONENTS = [
    dict(ref="U1", value="ESP32 DevKit V1 30p", fp="monstrinho:ESP32_DevKit_30p_Socket",
         pins=esp32_pins(), pos=(g(12), h(4), 0), silk="ESP32 (USB p/ baixo)", kind="esp32"),
    dict(ref="U2", value="MAX98357A", fp="Connector_PinSocket_2.54mm:PinSocket_1x07_P2.54mm_Vertical",
         pins=[("1", "LRC", "I2S_LRC"), ("2", "BCLK", "I2S_BCLK"), ("3", "DIN", "I2S_DIN"),
               ("4", "GAIN", None), ("5", "SD", None), ("6", "GND", "GND"), ("7", "VIN", "+5V")],
         pos=(g(43), h(4), 0), silk="SOM", kind="module"),
    dict(ref="J1", value="OLED olho esquerdo", fp="Connector_PinHeader_2.54mm:PinHeader_1x04_P2.54mm_Vertical",
         pins=[("1", "GND", "GND"), ("2", "VCC", "+3V3"), ("3", "SCL", "SCL_L"), ("4", "SDA", "SDA_L")],
         pos=(g(53), h(4), 0), silk="OLHO E", kind="conn"),
    dict(ref="J2", value="OLED olho direito", fp="Connector_PinHeader_2.54mm:PinHeader_1x04_P2.54mm_Vertical",
         pins=[("1", "GND", "GND"), ("2", "VCC", "+3V3"), ("3", "SCL", "SCL_R"), ("4", "SDA", "SDA_R")],
         pos=(g(58), h(4), 0), silk="OLHO D", kind="conn"),
    dict(ref="J3", value="Servo cabeca", fp="Connector_PinHeader_2.54mm:PinHeader_1x03_P2.54mm_Vertical",
         pins=[("1", "GND", "GND"), ("2", "5V", "+5V"), ("3", "SINAL", "SRV_PAN")],
         pos=(g(43), h(31), 0), silk="CAB", kind="servo"),
    dict(ref="J4", value="Servo boca", fp="Connector_PinHeader_2.54mm:PinHeader_1x03_P2.54mm_Vertical",
         pins=[("1", "GND", "GND"), ("2", "5V", "+5V"), ("3", "SINAL", "SRV_JAW")],
         pos=(g(49), h(31), 0), silk="BOCA", kind="servo"),
    dict(ref="J5", value="Servo braco esq", fp="Connector_PinHeader_2.54mm:PinHeader_1x03_P2.54mm_Vertical",
         pins=[("1", "GND", "GND"), ("2", "5V", "+5V"), ("3", "SINAL", "SRV_ARM_L")],
         pos=(g(54), h(31), 0), silk="BR.E", kind="servo"),
    dict(ref="J6", value="Servo braco dir", fp="Connector_PinHeader_2.54mm:PinHeader_1x03_P2.54mm_Vertical",
         pins=[("1", "GND", "GND"), ("2", "5V", "+5V"), ("3", "SINAL", "SRV_ARM_R")],
         pos=(g(60), h(31), 0), silk="BR.D", kind="servo"),
    dict(ref="J7", value="Botoes A B C", fp="Connector_PinHeader_2.54mm:PinHeader_1x04_P2.54mm_Vertical",
         pins=[("1", "A", "BTN_A"), ("2", "B", "BTN_B"), ("3", "C", "BTN_C"), ("4", "GND", "GND")],
         pos=(g(4), h(7), 0), silk="BOTOES", kind="conn"),
    dict(ref="J8", value="Toque (fita de cobre)", fp="Connector_PinHeader_2.54mm:PinHeader_1x02_P2.54mm_Vertical",
         pins=[("1", "CABECA", "TOUCH_HEAD"), ("2", "BARRIGA", "TOUCH_BELLY")],
         pos=(g(4), h(19), 0), silk="TOQUE", kind="conn"),
    dict(ref="J9", value="Energia (do boost 5V)", fp="Connector_PinHeader_2.54mm:PinHeader_1x03_P2.54mm_Vertical",
         pins=[("1", "+5V", "+5V"), ("2", "GND", "GND"), ("3", "BAT+", "VBAT")],
         pos=(g(4), h(30), 0), silk="5V GND BAT", kind="conn"),
    dict(ref="C1", value="1000uF 10V", fp="Capacitor_THT:CP_Radial_D10.0mm_P5.00mm",
         pins=[("1", "+", "+5V"), ("2", "-", "GND")], pos=(g(53), h(21), 0), silk="", kind="passive"),
    dict(ref="R1", value="100k", fp="Resistor_THT:R_Axial_DIN0207_L6.3mm_D2.5mm_P10.16mm_Horizontal",
         pins=[("1", "~", "VBAT"), ("2", "~", "VBAT_ADC")], pos=(g(35), h(23), 0), silk="", kind="passive"),
    dict(ref="R2", value="100k", fp="Resistor_THT:R_Axial_DIN0207_L6.3mm_D2.5mm_P10.16mm_Horizontal",
         pins=[("1", "~", "VBAT_ADC"), ("2", "~", "GND")], pos=(g(35), h(27), 0), silk="", kind="passive"),
    dict(ref="C2", value="100nF", fp="Capacitor_THT:C_Disc_D3.0mm_W1.6mm_P2.50mm",
         pins=[("1", "~", "VBAT_ADC"), ("2", "~", "GND")], pos=(g(36), h(31), 0), silk="", kind="passive"),
]

# Fora da placa (ligados por fio nas duas versoes)
OFFBOARD = [
    ("18650 +", "TP4056 B+", "vermelho", 60),
    ("18650 -", "TP4056 B-", "preto", 60),
    ("TP4056 OUT+", "Chave liga/desliga (pino 1)", "vermelho", 50),
    ("Chave liga/desliga (pino 2)", "MT3608 VIN+", "vermelho", 50),
    ("TP4056 OUT-", "MT3608 VIN-", "preto", 50),
    ("MT3608 VOUT+ (5.1V)", "J9 +5V", "vermelho", 80),
    ("MT3608 VOUT-", "J9 GND", "preto", 80),
    ("Chave liga/desliga (pino 2)", "J9 BAT+", "laranja", 80),
    ("MAX98357A + / -", "Alto-falante", "branco/preto", 100),
    ("Botao A, B, C (um lado)", "J7 A, B, C", "amarelo/verde/azul", 120),
    ("Botao A, B, C (outro lado)", "J7 GND", "preto", 120),
    ("Fita de cobre da cabeca", "J8 CABECA", "branco", 150),
    ("Fita de cobre da barriga", "J8 BARRIGA", "branco", 80),
]

BOARD = dict(x0=95.0, y0=96.0, x1=180.0, y1=152.0,
             holes=[(98.5, 99.5), (176.5, 99.5), (98.5, 148.5), (176.5, 148.5)])

def nets():
    out = {}
    for c in COMPONENTS:
        for num, name, net in c["pins"]:
            if net:
                out.setdefault(net, []).append((c["ref"], num, name))
    return out

if __name__ == "__main__":
    for n, p in sorted(nets().items()):
        print(f"{n:12s} " + ", ".join(f"{r}.{num}({nm})" for r, num, nm in p))
