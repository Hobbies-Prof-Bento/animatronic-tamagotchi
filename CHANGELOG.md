# Changelog

## [0.1.0] - 2026-11-28
Primeiro protótipo completo em arquivo (ainda não montado fisicamente).
### Adicionado
- Personagem Monstrinho Frankenstein: cabeça que gira, boca articulada que acompanha o som, 2 braços (4 × SG90).
- Corpo em MDF 3 mm com encaixes finger joint (6 chapas), lentes em acrílico, chapa 400 × 600 com 2 kits.
- 13 peças impressas paramétricas em OpenSCAD, todas sem suporte.
- Conferência automática de colisões (38 verificações).
- Esquema elétrico e PCB KiCad 7 (85 × 56 mm, THT, 2 camadas), Gerbers e furação; gerados de `tools/netlist.py`.
- Versão sem PCB: diagrama de fiação e tabela de 40 fios.
- Firmware base: tamagotchi (ovo → adulto), menu nos olhos, toque, dança com música, modo teste/calibração.
- Manual estilo LEGO (PDF/HTML, 17 páginas, 16 passos de montagem).
### Mudou desde o rascunho
- Personagem "Pipo" com orelhas trocado pelo Monstrinho com boca e braços.
- Só servos SG90; estimativa de custo revista para ≈ R$ 210 no varejo (1 unidade).
