# Firmware Monstrinho v0.1.0

PlatformIO (Arduino, ESP32 DevKit V1).

- Gravar: `pio run -t upload` · Monitor: `pio device monitor`
- **A + C ao ligar**: modo teste/calibração (A/C ajustam o servo, B passa ao próximo; depois testa toque e bateria).
- **A + B ao ligar**: reinicia o bichinho (novo ovo).
- Uso: A = próximo item do menu, B = confirmar, C = cancelar. Toque na cabeça = carinho, na barriga = comer.

Módulos: `pet` (necessidades, evolução, NVS) · `eyes` (dois OLED em barramentos I2C separados) · `motion` (4 servos: cabeça, boca, 2 braços; com suavização, máx. 2 ao mesmo tempo, desliga parados) · `sound` (efeitos sintetizados via I2S/MAX98357A).
