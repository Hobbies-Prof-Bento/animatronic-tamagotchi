# Monstrinho · kit animatronic tamagotchi

Bichinho virtual de mesa com cara de Frankenstein: dois olhos que são telinhas, som, cabeça que gira, boca que fala e bracinhos que dançam. Ele nasce de um ovo, cresce e precisa de cuidado, como um tamagotchi, só que de verdade, em cima da mesa. É um kit para imprimir, cortar, soldar e montar.

| Montado | Placa de circuito | Chapas do corpo |
|---|---|---|
| ![Monstrinho montado](docs/manual/img/capa.png) | ![Placa de circuito](docs/manual/img/pcb-frente.png) | ![Chapa de MDF para o laser](docs/manual/img/chapa-mdf.png) |

> **Versão 0.1.0: primeiro protótipo completo em arquivo, ainda não impresso, cortado nem montado.** O firmware ainda não foi compilado. Veja "Riscos e o que validar" na [proposta do projeto](docs/00-proposta-de-projeto.md).

## Como brincar

O Monstrinho nasce de um ovo (2 minutos), vira bebê, criança e adulto. Fome, humor, energia e higiene mudam com o tempo; se ele ficar abandonado, a saúde cai.

| Ação | Como |
|---|---|
| Menu | O botão **A** passa pelas opções nos olhos: Comer, Brincar, Dançar, Limpar, Dormir, Status. **B** confirma, **C** cancela. |
| Carinho | Toque no topo da cabeça: ele levanta os braços. |
| Comer | Toque na barriga (ou use o menu Comer). |
| Dançar | Menu Dançar: música e dancinha com cabeça e braços (precisa de energia). |
| Novo ovo | Ligue segurando **A + B**. |

A boca mexe junto com os sons. O estado fica salvo, então ele lembra de tudo quando é desligado. Para carregar, use o USB-C de trás: luz vermelha carregando, azul ou verde cheio.

## Como funciona

- **Movimento:** 4 microservos SG90, ligados direto no ESP32: cabeça gira ±60°, boca abre até 30° e cada braço vai de −30° a 120°. O firmware mexe no máximo 2 de cada vez e desliga o sinal dos que estão parados, sem zumbido e gastando menos bateria.
- **Olhos:** 2 telinhas OLED de 0,96", cada uma no seu barramento, então ninguém precisa mexer em resistor para mudar endereço.
- **Som:** amplificador I2S MAX98357A com alto-falante de 40 mm.
- **Toque:** fita de cobre colada por dentro da cabeça e da barriga funciona como sensor, através do plástico e do MDF.
- **Energia:** uma bateria 18650, carregador USB-C, chave e conversor que sobe para 5,1 V. O ESP32 lê a tensão da bateria.
- **Corpo:** caixa de MDF de 3 mm com encaixe dente a dente (100 × 76 × 80 mm), cortada a laser, e lentes dos olhos em acrílico fumê. Cabeça, boca, pescoço e braços são impressos sem suporte. Altura total de cerca de 175 mm.
- **Outras caras:** o Frankenstein é a primeira. Abóbora e espantalho podem usar o mesmo corpo e a mesma eletrônica, trocando só a casca da cabeça.

## Como montar

O [manual de montagem](docs/manual/manual-v0.1.0.pdf), no estilo LEGO, tem 5 capítulos: imprimir, cortar, soldar, montar em 16 passos e ligar, calibrar e jogar. As ilustrações saem dos próprios modelos 3D, então o manual acompanha cada versão.

Na solda, escolha uma de duas versões com as mesmas ligações:

1. **Com placa de circuito:** placa de 85 × 56 mm, 2 camadas, só furo passante, com Gerbers prontos para mandar fabricar.
2. **Sem placa:** fios e uma placa perfurada para 5V, GND e 3V3, com diagrama colorido e tabela de 40 fios com cor e comprimento.

Para calibrar, ligue segurando **A + C**: os olhos mostram cada servo e os botões fazem o ajuste fino.

**Custo:** cerca de R$ 210 por kit em componentes comprados no varejo (1 unidade). A lista completa está em [docs/bom.csv](docs/bom.csv).

## Onde está cada coisa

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

Ligações elétricas têm uma fonte única: `tools/netlist.py`. Esquema, PCB e tabela de fios são gerados dela. O modelo 3D tem 38 verificações automáticas de colisão (`tools/check_collisions.sh`), e a placa passa no DRC sem erros elétricos.

**Versão:** ver `VERSION` (atual 0.1.0) · histórico em `CHANGELOG.md`

## Licença

- **Firmware, scripts e código** (`firmware/`, `tools/`, `hardware/mechanical/openscad/`): MIT, ver `LICENSE`.
- **Peças, chapas, placa, esquema, manual e imagens**: Creative Commons Atribuição 4.0 Internacional (CC BY 4.0), ver `LICENSE-CC-BY-4.0.txt`.

Cite como: "Monstrinho, de Clístenes Grizafis Bento (MetaBee)".

## Autor

Clístenes Grizafis Bento · [MetaBee](https://metabee.tec.br)
