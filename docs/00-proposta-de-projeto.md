# Projeto · Kit Animatronic Tamagotchi "Monstrinho" · v0.1.0

> Status: **v0.1.0 = primeiro protótipo completo em arquivo**, ainda não impresso, cortado nem montado fisicamente. Ver "Riscos e o que validar" no fim.

## 1. Conceito

Um bichinho virtual de mesa com cara de monstro de Halloween. A primeira "skin" é o **Frankenstein**: cabeça quadrada com cabelo preto, sobrancelha pesada, parafusos no pescoço e boca costurada. Ele gira a cabeça, abre e fecha a boca junto com os sons, mexe os dois bracinhos, dança, e tem as necessidades de um tamagotchi (fome, humor, energia, higiene, saúde). O comprador imprime/corta (ou recebe as peças), solda, monta seguindo o manual estilo LEGO e "choca o ovo".

**Skins futuras** (Jack abóbora, espantalho): mesmo corpo, mesma eletrônica, mesma base da cabeça e mesma boca. Muda só a casca P-01 (e, se quiser, os braços). Dá para vender o kit base e as skins à parte.

## 2. Movimento: 4 servos SG90

| Servo | Eixo | Pino ESP32 | Faixa no firmware |
|---|---|---|---|
| Cabeça | gira ±60° | GPIO13 | −60…+60 |
| Boca | abre até 30° | GPIO14 | 0…30 |
| Braço esquerdo | ombro, de baixo até para cima | GPIO16 | −30…120 |
| Braço direito | idem (espelhado) | GPIO17 | −30…120 |

Os servos ligam direto no ESP32 (sem PCA9685). O firmware mexe no máximo 2 de cada vez e desliga o sinal dos que estão parados (sem zumbido, menos consumo).

## 3. Eletrônica

- **ESP32 DevKit V1 (30 pinos)** em soquete.
- **2 OLED SSD1306 0,96"**: cada um num barramento I2C próprio (GPIO21/22 e GPIO18/19), os dois no endereço de fábrica 0x3C. Ninguém precisa mexer em resistor SMD.
- **MAX98357A** (I2S, GPIO25/26/27) + alto-falante 40 mm. A boca acompanha o envelope do som.
- **Toque capacitivo** com fita de cobre: cabeça (GPIO32) e barriga (GPIO33).
- **Botões A/B/C** (GPIO23/5/4).
- **Energia**: 18650 → TP4056 USB-C → chave → MT3608 ajustado em 5,1 V. Tensão da bateria lida no GPIO35 por divisor 100k/100k colocado depois da chave (não descarrega desligado).
- Mapa completo de pinos e ligações: `tools/netlist.py` (fonte única que gera esquema, PCB e tabela de fios).

## 4. Mecânica

| Sistema | Processo | Arquivos |
|---|---|---|
| Corpo (caixa 100 × 76 × 80 mm, encaixe finger joint) | Laser, MDF 3 mm | `hardware/laser/` |
| Lentes dos olhos | Laser, acrílico fumê 3 mm | `hardware/laser/` |
| Cabeça 90 × 72 × 78 mm, boca, base da cabeça, pescoço, braços, suportes | Impressão 3D sem suporte | `hardware/mechanical/stl/` |

- Altura total ≈ 175 mm. Tudo paramétrico em OpenSCAD (`hardware/mechanical/openscad/params.scad`): espessura do MDF, kerf, folgas, medidas do servo, tamanhos.
- **Conferência de colisões automática** (`tools/check_collisions.sh`): 38 verificações, incluindo a boca em 0/15/30°, a cabeça girando ±60° e os braços de −30° a 120°.

## 5. Duas versões elétricas

1. **Com PCB** (`hardware/electrical/pcb/`): placa 85 × 56 mm, 2 camadas, só furo passante, plano de GND nas duas faces, Gerbers prontos. DRC sem erros elétricos e 0 conexões faltando.
2. **Sem PCB** (`hardware/electrical/wiring-sem-pcb/`): mesmas ligações com fios, um barramento em placa perfurada para 5V/GND/3V3 e os conectores dos servos. Diagrama colorido + tabela de 40 fios com cor e comprimento.

## 6. Firmware (`firmware/`, PlatformIO)

Ovo → bebê → criança → adulto; necessidades que mudam com o tempo; menu nos olhos (Comer, Brincar, Dançar, Limpar, Dormir, Status); carinho na cabeça; comer pela barriga; dancinha com música; estado salvo na flash; **modo teste/calibração** (ligar segurando A+C); reiniciar ovo (A+B).

## 7. Custo

Componentes no varejo, 1 unidade: **≈ R$ 210 por kit** (`docs/bom.csv`). Os maiores itens são ESP32, 4 servos, 2 OLEDs, bateria e amplificador. Comprando em lote (10+) no AliExpress a conta costuma cair 30–40%. Para baratear mais: versão só USB, sem bateria/TP4056/MT3608 (−R$ 28).

## 8. Documentação e versões

- `VERSION` + `CHANGELOG.md` (versão semântica). Peças com código P-xx (impressa), L-xx (laser), E-xx (eletrônica), F-xx (fixador).
- **Manual estilo LEGO**: `docs/manual/manual-v0.1.0.pdf` (e .html), 17 páginas: imprimir, cortar, soldar (PCB, sem PCB, chicote de energia), montar em 16 passos e jogar. As ilustrações são renderizadas dos próprios modelos 3D, então o manual acompanha cada versão (`tools/gen_manual.py`).

## 9. Como regerar tudo

```
tools/build_electrical.sh   # esquema, PCB roteada, Gerbers, PDFs, DRC (KiCad 7)
tools/build_mech.sh         # STL, SVG/DXF do laser (OpenSCAD)
tools/check_collisions.sh   # colisões
python3 tools/gen_wiring.py hardware/electrical/wiring-sem-pcb
python3 tools/gen_manual.py --pdf
```

## 10. Riscos e o que validar no primeiro protótipo

1. **Firmware ainda não foi compilado.** Compile na sua máquina e abra uma issue no repositório se aparecer algum erro.
2. **Folgas de impressão e encaixes do MDF**: imprima primeiro P-12 + P-05 e corte um canto da caixa para calibrar `KERF`/`T`.
3. **SG90 de marcas diferentes** variam ±0,5 mm e o braço que vem junto varia bastante. Confira os bolsos dos braços (P-03, P-06, P-12) com o seu lote.
4. **Distância entre fileiras do ESP32**: a PCB usa 25,4 mm (o mais comum no DevKit 30 pinos). Existem placas com 22,9 mm.
5. **Toque através do PLA/MDF**: o limiar está em 70% da leitura inicial; pode precisar de ajuste.
6. **Peso da cabeça no SG90**: o colar segura balanço, mas se a cabeça tremer, trocar o servo do pescoço por MG90S (mesmo tamanho).
