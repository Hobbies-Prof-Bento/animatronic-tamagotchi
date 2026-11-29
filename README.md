# Monstrinho · kit animatronic tamagotchi

Bichinho virtual físico com cara de Frankenstein: ESP32, dois olhos OLED, som, cabeça que gira, boca que fala e bracinhos que dançam. Kit DIY para imprimir, cortar, soldar e montar.

**Versão:** ver `VERSION` (atual 0.1.0) · histórico em `CHANGELOG.md`

| Quero... | Abra |
|---|---|
| Entender o projeto | `docs/00-proposta-de-projeto.md` |
| Montar (manual estilo LEGO) | `docs/manual/manual-v0.1.0.pdf` |
| Lista de materiais | `docs/bom.csv` |
| Imprimir | `hardware/mechanical/stl/` |
| Cortar | `hardware/laser/svg/` (chapas) e `hardware/laser/dxf/` |
| Mandar fabricar a PCB | `hardware/electrical/pcb/monstrinho-gerbers.zip` |
| Esquema elétrico | `hardware/electrical/schematic/monstrinho-esquema.pdf` |
| Versão sem PCB | `hardware/electrical/wiring-sem-pcb/` |
| Editar o modelo 3D | `hardware/mechanical/openscad/` (`params.scad` primeiro) |
| Editar a PCB | `hardware/electrical/pcb/kicad/` (KiCad 7) |
| Firmware | `firmware/` (PlatformIO) |
| Regerar tudo | `tools/` (ver seção 9 da proposta) |

Ligações elétricas têm uma fonte única: `tools/netlist.py`. Esquema, PCB e tabela de fios são gerados dela.

## Licença

- **Firmware, scripts e código** (`firmware/`, `tools/`, `hardware/mechanical/openscad/`): MIT, ver `LICENSE`.
- **Peças, chapas, placa, esquema, manual e imagens**: Creative Commons Atribuição 4.0 Internacional (CC BY 4.0), ver `LICENSE-CC-BY-4.0.txt`.

Cite como: "Monstrinho, de Clístenes Grizafis Bento (MetaBee)".

## Autor

Clístenes Grizafis Bento · [MetaBee](https://metabee.tec.br)
