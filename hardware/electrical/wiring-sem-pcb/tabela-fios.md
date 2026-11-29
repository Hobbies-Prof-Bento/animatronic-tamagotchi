# Tabela fio a fio (versao sem PCB) v0.1.0

Corte cada fio no comprimento indicado (+10 mm de folga), desencape 3 mm, estanhe as pontas,
coloque o termorretratil ANTES de soldar. Marque cada fio com fita e o codigo (W01, W02...).

| Fio | Rede | De | Para | Cor | mm |
|---|---|---|---|---|---|
| W01 | +3V3 | Barramento 3V3 | ESP32 pino 3V3 | laranja | 40 |
| W02 | +3V3 | Barramento 3V3 | OLED esquerdo VCC | laranja | 160 |
| W03 | +3V3 | Barramento 3V3 | OLED direito VCC | laranja | 160 |
| W04 | +5V | Barramento 5V | ESP32 pino VIN | vermelho | 40 |
| W05 | +5V | Barramento 5V | MAX98357A VIN | vermelho | 120 |
| W06 | +5V | Barramento 5V | MT3608 VOUT+ | vermelho | 120 |
| W07 | +5V | Barramento 5V | Capacitor 1000uF (+) soldado direto no barramento | vermelho | - |
| W08 | GND | Barramento GND | ESP32 pino GND | preto | 40 |
| W09 | GND | Barramento GND | ESP32 pino GND | preto | 40 |
| W10 | GND | Barramento GND | MAX98357A GND | preto | 120 |
| W11 | GND | Barramento GND | OLED esquerdo GND | preto | 160 |
| W12 | GND | Barramento GND | OLED direito GND | preto | 160 |
| W13 | GND | Barramento GND | Botoes (lado comum) | preto | 140 |
| W14 | GND | Barramento GND | MT3608 VOUT- | preto | 120 |
| W15 | GND | Barramento GND | Capacitor 1000uF (-) soldado direto no barramento | preto | - |
| W16 | BTN_A | ESP32 pino D23 | Botao A | amarelo | 130 |
| W17 | BTN_B | ESP32 pino D5 | Botao B | verde | 130 |
| W18 | BTN_C | ESP32 pino D4 | Botao C | azul | 130 |
| W19 | I2S_BCLK | ESP32 pino D26 | MAX98357A BCLK | roxo | 110 |
| W20 | I2S_DIN | ESP32 pino D27 | MAX98357A DIN | marrom | 110 |
| W21 | I2S_LRC | ESP32 pino D25 | MAX98357A LRC | verde | 110 |
| W22 | SCL_L | ESP32 pino D22 | OLED esquerdo SCL | amarelo | 150 |
| W23 | SCL_R | ESP32 pino D19 | OLED direito SCL | amarelo | 150 |
| W24 | SDA_L | ESP32 pino D21 | OLED esquerdo SDA | azul | 150 |
| W25 | SDA_R | ESP32 pino D18 | OLED direito SDA | azul | 150 |
| W26 | SRV_ARM_L | ESP32 pino D16 | Servo braco E (conector 3 pinos, fio SINAL) | laranja (do servo) | 120 |
| W27 | SRV_ARM_R | ESP32 pino D17 | Servo braco D (conector 3 pinos, fio SINAL) | laranja (do servo) | 120 |
| W28 | SRV_JAW | ESP32 pino D14 | Servo boca (conector 3 pinos, fio SINAL) | laranja (do servo) | 150 |
| W29 | SRV_PAN | ESP32 pino D13 | Servo cabeca (conector 3 pinos, fio SINAL) | laranja (do servo) | 130 |
| W30 | TOUCH_BELLY | ESP32 pino D33 | Fita de cobre barriga | cinza/branco | 180 |
| W31 | TOUCH_HEAD | ESP32 pino D32 | Fita de cobre cabeca | cinza/branco | 180 |
| W32 | VBAT | Chave liga/desliga (pino 2) | Outra ponta de R1 | rosa | 80 |
| W33 | VBAT_ADC | ESP32 pino D35 | Ponto do divisor: R1 + R2 + C2 torcidos e soldados juntos | ciano | 60 |
| W34 | GND | Outra ponta de R2 e de C2 | Barramento GND | preto | 40 |
| W35 | energia/som | 18650 + | TP4056 B+ | vermelho | 60 |
| W36 | energia/som | 18650 - | TP4056 B- | preto | 60 |
| W37 | energia/som | TP4056 OUT+ | Chave liga/desliga (pino 1) | vermelho | 50 |
| W38 | energia/som | Chave liga/desliga (pino 2) | MT3608 VIN+ | vermelho | 50 |
| W39 | energia/som | TP4056 OUT- | MT3608 VIN- | preto | 50 |
| W40 | energia/som | MAX98357A + / - | Alto-falante | branco/preto | 100 |

## Barramento (tirinha de placa perfurada 3 x 12 furos)

- Fileira 1 = **5V**, fileira 2 = **GND**, fileira 3 = **3V3**. Una os furos de cada fileira com uma ponte de solda ou fio nu.
- Solde 4 barras de 3 pinos machos (servos) atravessando as fileiras: pino de cima no GND, do meio no 5V... 
  ATENCAO: confira a ordem do cabo do servo: **marrom = GND, vermelho = 5V, laranja = sinal**. O pino de sinal de cada servo recebe o fio do ESP32 (W da tabela).
- O capacitor de 1000 uF vai soldado entre 5V e GND do barramento, com a faixa branca (-) no GND.

## Divisor da bateria

R1 (100k), R2 (100k) e C2 (100 nF) ficam soldados no ar, em Y, encapados com termorretratil:
R1 vai da chave (BAT+) ao ponto central; R2 e C2 vao do ponto central ao GND; o ponto central vai ao pino D35 do ESP32.