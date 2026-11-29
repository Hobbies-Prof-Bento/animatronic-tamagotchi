"""Gera o manual estilo LEGO (HTML + PDF) do Monstrinho a partir das imagens em docs/manual/img.
Uso: python3 tools/gen_manual.py   (PDF requer playwright + chromium)
"""
import os, csv, html, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAN = os.path.join(ROOT, "docs", "manual")
VERSION = open(os.path.join(ROOT, "VERSION")).read().strip()
E = html.escape

# ---------------------------------------------------------------- conteudo
PRINT = [  # codigo, nome, qtd, material, tempo aprox, observacao
    ("P-01", "Cabeça", 1, "PLA verde + preto", "6 h", "Topo na mesa. Pause na altura de 10 mm e troque o filamento preto (cabelo) por verde (pele). Sem suporte."),
    ("P-02", "Base da cabeça", 1, "PLA cinza", "1 h 30", "Placa na mesa, suportes para cima."),
    ("P-03", "Boca", 1, "PLA verde", "40 min", "Frente da boca na mesa."),
    ("P-04", "Trava dos olhos", 1, "PLA qualquer", "20 min", ""),
    ("P-05", "Colar do pescoço", 1, "PLA branco/cinza", "30 min", "Use 3 paredes: é a superfície onde a cabeça gira."),
    ("P-06", "Braço esquerdo", 1, "PLA verde", "40 min", "Bolso do servo para cima. Pinte o punho de preto ou troque o filamento na altura do punho."),
    ("P-07", "Braço direito", 1, "PLA verde", "40 min", "Igual ao P-06."),
    ("P-08", "Suporte dos botões", 1, "PLA qualquer", "30 min", ""),
    ("P-09", "Berço de energia", 1, "PLA qualquer", "30 min", ""),
    ("P-10", "Espaçadores da PCB", 4, "PLA/PETG", "40 min", "100% de preenchimento."),
    ("P-11", "Anel do alto-falante", 1, "PLA qualquer", "20 min", ""),
    ("P-12", "Pescoço", 1, "PETG (preferível) ou PLA", "30 min", "Recebe o braço duplo do servo: 4 paredes, 40% de preenchimento."),
    ("P-13", "Tampinha do topo", 1, "PLA preto", "5 min", ""),
]
LASER = [
    ("L-01", "Base", "MDF 3 mm", "Corte + gravação do nome por dentro"),
    ("L-02", "Tampa", "MDF 3 mm", "Corte"),
    ("L-03", "Frente", "MDF 3 mm", "Corte + gravação (MONSTRINHO, A B C)"),
    ("L-04", "Costas", "MDF 3 mm", "Corte"),
    ("L-05", "Lateral esquerda", "MDF 3 mm", "Corte"),
    ("L-06", "Lateral direita", "MDF 3 mm", "Corte"),
    ("L-07", "Lentes dos olhos (2x)", "Acrílico fumê 3 mm", "Corte"),
]

STEPS = [  # (imagem, titulo, [(qtd, item)], texto)
    ("passo01", "Base", [(1, "L-01 Base"), (4, "P-10 Espaçador"), (1, "Suporte da bateria"), (6, "Parafuso M3x10 + porca")],
     "Parafuse os 4 espaçadores por baixo da base. Parafuse o suporte da bateria entre eles, com os fios virados para trás."),
    ("passo02", "Energia", [(1, "P-09 Berço"), (1, "TP4056 (carregador)"), (1, "MT3608 (5 V)"), (2, "Parafuso M3x10 + porca")],
     "Use o chicote de energia já soldado (capítulo Soldar). Encaixe o TP4056 com o USB-C encostado na parede de trás e o MT3608 ao lado. Prenda o berço na base."),
    ("passo03", "Frente", [(1, "L-03 Frente"), (1, "Alto-falante 40 mm"), (1, "P-11 Anel"), (1, "P-08 Suporte"), (3, "Botão 12x12 com capa"), (5, "Parafuso M2x8"), (1, "Fita de cobre 6 cm")],
     "Por dentro: alto-falante + anel (3 parafusos vindos de fora) e suporte com os 3 botões (2 parafusos). Cole a fita de cobre atrás da palavra MONSTRINHO (é a barriga sensível ao toque) e solde um fio nela."),
    ("passo04", "Laterais e ombros", [(2, "L-05/L-06 Laterais"), (2, "Servo SG90"), (4, "Parafuso do servo")],
     "Prenda um servo em cada lateral, por dentro, com o eixo para fora e mais perto da frente. Encaixe as laterais na base e na frente."),
    ("passo05", "Placa", [(1, "Placa montada (PCB ou sem PCB)"), (4, "Parafuso M3x6")],
     "Parafuse a placa nos espaçadores com o USB do ESP32 virado para trás. Ligue: braços em BR.E e BR.D, botões, toque, energia (J9) e os fios do alto-falante no MAX98357A."),
    ("passo06", "Costas", [(1, "L-04 Costas"), (1, "Chave gangorra")],
     "Encaixe a chave pelo lado de fora (ela trava sozinha) e encaixe as costas. Confira que o USB-C do carregador e o USB do ESP32 aparecem nos furos."),
    ("passo07", "Servo do pescoço", [(1, "L-02 Tampa"), (1, "Servo SG90"), (2, "Parafuso do servo")],
     "Com a tampa fora da caixa, prenda o servo por baixo, eixo para cima no centro. Passe pelo furo de trás os cabos que vão para a cabeça: 2 olhos, servo da boca e toque da cabeça (deixe 12 cm sobrando)."),
    ("passo08", "Colar", [(1, "P-05 Colar"), (4, "Parafuso M2x8")],
     "Parafuse o colar por baixo da tampa, em volta do servo. Ligue o servo do pescoço em CAB e encaixe a tampa na caixa. O corpo está pronto!"),
    ("passo09", "Lentes", [(1, "P-01 Cabeça"), (2, "L-07 Lente acrílica")],
     "Por dentro da cabeça, assente cada lente no rebaixo atrás do olho. Uma gota de cola ou fita transparente segura. Cole a fita de cobre no teto por dentro, longe do furo central."),
    ("passo10", "Olhos", [(2, "Display OLED 0,96\""), (2, "Cabo de 4 fios")],
     "Apoie cada OLED com o vidro contra a lente e os pinos para cima. O olho esquerdo do monstrinho é o da SUA direita quando você olha para ele."),
    ("passo11", "Trava dos olhos", [(1, "P-04 Trava"), (3, "Parafuso M2x8")],
     "Prenda a trava sobre os dois displays. Aperte só até encostar: vidro de OLED trinca fácil."),
    ("passo12", "Base da cabeça", [(1, "P-02 Base"), (1, "P-12 Pescoço"), (1, "Braço duplo do servo"), (1, "Servo SG90"), (3, "Parafuso M2x8"), (4, "Parafuso pequeno do servo")],
     "Prenda o braço duplo no P-12 (2 parafusinhos) e o P-12 embaixo da base (3 parafusos por cima). Prenda o servo da boca no suporte, eixo para dentro."),
    ("passo13", "Boca", [(1, "P-03 Boca"), (1, "Braço simples do servo"), (1, "Parafuso M3x12")],
     "Rode o modo teste (A+C) para centralizar o servo. Encaixe o braço no bolso da boca, empurre no eixo com a boca FECHADA e passe o parafuso M3 pelo suporte direito como eixo."),
    ("passo14", "Fechar a cabeça", [(4, "Parafuso M2x10")],
     "Passe todos os cabos pela fenda em arco da base. Encaixe a base na cabeça e parafuse por baixo nas 4 colunas."),
    ("passo15", "Cabeça no pescoço", [(1, "Parafuso central do servo"), (1, "P-13 Tampinha")],
     "Centralize o servo do pescoço (modo teste). Encaixe a cabeça olhando para a frente, aperte o parafuso central pelo furo do topo e feche com a tampinha."),
    ("passo16", "Braços", [(2, "P-06/P-07 Braço"), (2, "Braço simples do servo"), (2, "Parafuso central do servo")],
     "Prenda um braço simples em cada braço impresso. Com os servos centralizados, encaixe os braços apontando para baixo e aperte o parafuso central."),
]

SOLDER_PCB = [
    ("R1, R2 (100k) e C2 (100 nF)", "Os mais baixos primeiro. Resistor não tem lado."),
    ("Barras de pinos: J1 a J9", "Solde um pino, confira se ficou reto, depois os outros."),
    ("Soquetes do ESP32 (2x15) e do MAX98357A (1x7)", "Encaixe o ESP32 nos soquetes ANTES de soldar: assim eles ficam alinhados. Depois retire."),
    ("C1 (1000 µF)", "Tem lado! A faixa branca (−) vai no furo redondo; o + no furo quadrado."),
    ("Conferência", "Sem nada encaixado, meça com o multímetro: 5V-GND e 3V3-GND não podem dar curto."),
]

TOOLS = ["Ferro de solda 40-60 W, estanho 0,8 mm e esponja", "Multímetro", "Chave Phillips pequena (#0 e #1)",
         "Alicate de corte e desencapador", "Termorretrátil ou fita isolante", "Estilete e lixa fina (rebarbas)", "Cola branca para madeira (opcional)"]

# ---------------------------------------------------------------- html
CSS = """
@page { size: A4; margin: 0; }
:root { --ink:#1b1b1b; --orange:#ff8c00; --green:#4e9a3a; --paper:#ffffff; --soft:#f3f1ec; }
* { box-sizing: border-box; }
body { margin:0; font-family: "Helvetica Neue", Arial, sans-serif; color:var(--ink); background:#ddd; }
.page { width:210mm; min-height:297mm; margin:10px auto; background:var(--paper); padding:14mm 14mm 12mm; position:relative; page-break-after:always; overflow:hidden; }
@media print { body { background:none; } .page { margin:0; } }
.foot { position:absolute; bottom:6mm; left:14mm; right:14mm; font-size:9pt; color:#888; display:flex; justify-content:space-between; }
h1 { font-size:30pt; margin:0 0 4mm; } h2 { font-size:20pt; margin:0 0 4mm; border-bottom:3px solid var(--orange); padding-bottom:2mm; }
.cover { background: linear-gradient(#1d2b1a, #3c5a2e); color:#fff; text-align:center; }
.cover img { width:150mm; margin-top:6mm; } .cover .sub { font-size:14pt; opacity:.85 }
.step { display:grid; grid-template-columns: 62mm 1fr; gap:6mm; align-items:start; margin-bottom:6mm; }
.num { font-size:54pt; font-weight:800; color:var(--orange); line-height:1; }
.need { background:var(--soft); border:2px solid #222; border-radius:4mm; padding:3mm 4mm; font-size:10.5pt; }
.need b { display:block; margin-bottom:1.5mm; font-size:9pt; letter-spacing:.06em; text-transform:uppercase; }
.need div { margin:0.8mm 0; } .need .q { display:inline-block; min-width:9mm; font-weight:700; }
.shot { width:100%; border-radius:3mm; background:#f7f7f7; }
.txt { font-size:12pt; line-height:1.45; margin-top:3mm; }
.two .step { margin-bottom:4mm; } .two .shot { max-height:88mm; object-fit:contain; }
table { border-collapse:collapse; width:100%; font-size:9.5pt; } td, th { border:1px solid #bbb; padding:1.6mm 2mm; vertical-align:top; } th { background:var(--soft); text-align:left; }
.grid { display:grid; grid-template-columns: repeat(4, 1fr); gap:3mm; } .grid figure { margin:0; text-align:center; font-size:9pt; }
.grid img { width:100%; background:#f7f7f7; border-radius:2mm; }
.warn { border-left:5px solid #d62728; background:#fdeeee; padding:3mm 4mm; margin:3mm 0; font-size:11pt; }
.tip { border-left:5px solid var(--green); background:#eef7ea; padding:3mm 4mm; margin:3mm 0; font-size:11pt; }
ul { margin:2mm 0; padding-left:6mm; } li { margin:1mm 0; }
"""

pages, pn = [], [0]
def page(body, cls=""):
    pn[0] += 1
    pages.append(f'<section class="page {cls}">{body}<div class="foot"><span>Monstrinho · Manual de montagem · v{E(VERSION)}</span><span>{pn[0]}</span></div></section>')

def img(name): return f"img/{name}.png"

# capa
page(f'<h1 style="margin-top:18mm;font-size:42pt">MONSTRINHO</h1><div class="sub">Bichinho virtual animatrônico para montar · kit v{E(VERSION)}</div>'
     f'<img src="{img("capa")}"><p class="sub">Imprimir · Cortar · Soldar · Montar · Jogar</p>', "cover")

# antes de comecar
need = "".join(f"<li>{E(t)}</li>" for t in TOOLS)
page(f"""<h2>Antes de começar</h2>
<p class="txt">Este manual tem 5 capítulos. Cada passo de montagem mostra <b>o que você vai precisar</b> e a peça nova em <b style="color:var(--orange)">laranja</b>.</p>
<ol class="txt"><li>Imprimir as peças (Bambu Lab P1S ou outra impressora)</li><li>Cortar as chapas (laser CO2)</li>
<li>Soldar: escolha <b>com placa (PCB)</b> ou <b>sem placa (fios)</b></li><li>Montar (16 passos)</li><li>Ligar, calibrar e jogar</li></ol>
<h3>Ferramentas</h3><ul class="txt">{need}</ul>
<div class="warn"><b>Bateria 18650:</b> use célula com proteção, nunca inverta os fios e não deixe carregando sem supervisão nas primeiras vezes.</div>
<div class="tip"><b>Peças com código:</b> P = impressa, L = laser, E = eletrônica, F = fixador. A lista completa está em <code>docs/bom.csv</code>.</div>""")

# 1. imprimir
rows = "".join(f"<tr><td><b>{c}</b></td><td>{E(n)}</td><td>{q}</td><td>{E(m)}</td><td>{t}</td><td>{E(o)}</td></tr>" for c, n, q, m, t, o in PRINT)
page(f"""<h2>1 · Imprimir</h2>
<p class="txt">Arquivos em <code>hardware/mechanical/stl/</code>. Todos já estão na posição certa de impressão e <b>nenhum precisa de suporte</b>.</p>
<div class="tip"><b>Configuração base (Bambu Studio):</b> bico 0,4 · camada 0,2 mm · 3 paredes · 20% de preenchimento giroide · placa texturizada PEI. PLA para tudo; PETG opcional no P-12.</div>
<table><tr><th>Código</th><th>Peça</th><th>Qtd</th><th>Material</th><th>Tempo</th><th>Dica</th></tr>{rows}</table>
<div class="tip"><b>Cabelo do Frankenstein sem AMS:</b> no Bambu Studio, clique com o botão direito na barra de camadas na altura de 10 mm do P-01 e escolha "Adicionar pausa" (ou troca de filamento). Comece com preto e troque para verde.</div>""")
figs = "".join(f'<figure><img src="{img(c)}"><figcaption><b>{c}</b> {E(n)}</figcaption></figure>' for c, n, *_ in PRINT if c != "P-07")
page(f'<h2>1 · Peças impressas na mesa</h2><div class="grid">{figs}</div>')

# 2. cortar
rows = "".join(f"<tr><td><b>{c}</b></td><td>{E(n)}</td><td>{E(m)}</td><td>{E(o)}</td></tr>" for c, n, m, o in LASER)
page(f"""<h2>2 · Cortar</h2>
<p class="txt">Arquivos em <code>hardware/laser/svg/</code> (chapas prontas) e <code>hardware/laser/dxf/</code> (peça por peça). <span style="color:#d00">Vermelho = cortar</span>, preto = gravar.</p>
<table><tr><th>Código</th><th>Peça</th><th>Material</th><th>Operação</th></tr>{rows}</table>
<div class="tip"><b>Ponto de partida (CO2 60 W, ajuste à sua máquina):</b> MDF 3 mm corte 12-15 mm/s a 55-65%; gravação raster 250-300 mm/s a 18-25%. Acrílico 3 mm corte 10-12 mm/s a 60-70%. Faça antes um teste de encaixe com um canto.</div>
<div class="warn"><b>Encaixes justos ou frouxos?</b> Meça a espessura real da chapa e o kerf do seu laser e altere <code>T</code> e <code>KERF</code> em <code>openscad/params.scad</code>; rode <code>tools/build_mech.sh</code> para gerar de novo.</div>
<img class="shot" style="max-height:120mm;object-fit:contain" src="{img('chapa-mdf')}">
<p class="txt" style="font-size:10pt">Acima: 1 corpo. O arquivo chapa-mdf3mm-2-kits.svg encaixa 2 corpos numa chapa de 400 × 600 mm.</p>""")

# 3. soldar
rows = "".join(f"<tr><td><b>{i + 1}</b></td><td>{E(a)}</td><td>{E(b)}</td></tr>" for i, (a, b) in enumerate(SOLDER_PCB))
page(f"""<h2>3A · Soldar com placa (PCB)</h2>
<p class="txt">Gerbers em <code>hardware/electrical/pcb/monstrinho-gerbers.zip</code> (JLCPCB/PCBWay: 2 camadas, 1,6 mm). Só componentes de furo passante.</p>
<img class="shot" style="max-height:105mm;object-fit:contain" src="{img('pcb-frente')}">
<table><tr><th>#</th><th>Solde</th><th>Dica</th></tr>{rows}</table>
<div class="tip"><b>Conectores dos servos (CAB, BOCA, BR.E, BR.D):</b> pino quadrado = GND = fio <b>marrom</b>; meio = 5 V (vermelho); último = sinal (laranja).</div>""")
page(f"""<h2>3B · Soldar sem placa (fios)</h2>
<p class="txt">Mesmas ligações, feitas com fios. A tabela fio a fio (W01, W02...) com cor e comprimento está em <code>hardware/electrical/wiring-sem-pcb/tabela-fios.md</code>.</p>
<img class="shot" src="{img('fiacao-sem-pcb')}">
<ul class="txt"><li>Faça um <b>barramento</b> numa tirinha de placa perfurada: fileiras 5V, GND e 3V3, com os 4 conectores dos servos e o capacitor de 1000 µF.</li>
<li>Divisor da bateria: R1, R2 e C2 soldados em Y, cobertos com termorretrátil, ponto do meio no pino D35.</li>
<li>Coloque o termorretrátil <b>antes</b> de soldar cada fio.</li></ul>""")
page(f"""<h2>3C · Chicote de energia (as duas versões)</h2>
<ol class="txt"><li>Suporte da bateria: vermelho em <b>B+</b>, preto em <b>B−</b> do TP4056.</li>
<li>TP4056 <b>OUT+</b> → chave liga/desliga (pino 1). Chave (pino 2) → MT3608 <b>VIN+</b>.</li>
<li>TP4056 <b>OUT−</b> → MT3608 <b>VIN−</b>.</li>
<li>Coloque a bateria, ligue a chave e gire o parafusinho do MT3608 até o multímetro marcar <b>5,1 V</b> em VOUT. <b>Só depois</b> ligue à placa.</li>
<li>Cabo de 3 fios para J9: VOUT+ → 5V, VOUT− → GND, chave (pino 2) → BAT+.</li></ol>
<div class="warn">Pular o ajuste do MT3608 pode queimar o ESP32 e os servos: ele costuma vir de fábrica regulado em 12 V ou mais.</div>
<div class="tip"><b>Alto-falante:</b> dois fios do alto-falante nos bornes + e − do MAX98357A. <b>Toque:</b> um fio de cada fita de cobre até J8 (CABECA e BARRIGA).</div>""")

# 4. montar (2 passos por pagina)
for i in range(0, len(STEPS), 2):
    body = '<h2>4 · Montar</h2><div class="two">' if i == 0 else '<div class="two">'
    for j in range(i, min(i + 2, len(STEPS))):
        im, title, need, txt = STEPS[j]
        items = "".join(f'<div><span class="q">{q}x</span>{E(n)}</div>' for q, n in need)
        body += (f'<div class="step"><div><div class="num">{j + 1}</div><div style="font-weight:700;font-size:13pt;margin:1mm 0 3mm">{E(title)}</div>'
                 f'<div class="need"><b>Você vai precisar</b>{items}</div></div>'
                 f'<div><img class="shot" src="{img(im)}"><div class="txt">{E(txt)}</div></div></div>')
    page(body + "</div>")

# 5. ligar e jogar
page(f"""<h2>5 · Ligar, calibrar e jogar</h2>
<h3>Gravar o firmware (uma vez)</h3>
<ol class="txt"><li>Instale o VS Code + PlatformIO e abra a pasta <code>firmware/</code>.</li><li>Ligue o USB do ESP32 pelo furo de trás e clique em <b>Upload</b>.</li></ol>
<h3>Modo teste e calibração</h3>
<p class="txt">Ligue segurando <b>A + C</b>. Os olhos mostram o nome do servo e o ajuste:
<b>A</b> e <b>C</b> mexem o ajuste fino, <b>B</b> passa para o próximo (cabeça, boca, braço E, braço D). Depois toque na cabeça e na barriga para testar, e veja a tensão da bateria. Tudo fica salvo.</p>
<h3>Como brincar</h3>
<table><tr><th>Ação</th><th>Como</th></tr>
<tr><td>Menu</td><td><b>A</b> passa: Comer, Brincar, Dançar, Limpar, Dormir, Status. <b>B</b> confirma, <b>C</b> cancela.</td></tr>
<tr><td>Carinho</td><td>Toque no topo da cabeça: ele levanta os braços.</td></tr>
<tr><td>Comer</td><td>Toque na barriga (ou menu Comer).</td></tr>
<tr><td>Dançar</td><td>Menu Dançar: música e dancinha com cabeça e braços (precisa de energia).</td></tr>
<tr><td>Novo ovo</td><td>Ligue segurando <b>A + B</b>.</td></tr></table>
<p class="txt">O monstrinho nasce de um ovo (2 minutos), vira bebê, criança e adulto. Fome, humor, energia e higiene mudam com o tempo; se ficar abandonado, a saúde cai. A boca mexe junto com os sons.</p>
<div class="tip"><b>Carregar:</b> USB-C de trás (no TP4056). Luz vermelha = carregando, azul/verde = cheio.</div>
<h3>Problemas comuns</h3>
<table><tr><th>Sintoma</th><th>Verifique</th></tr>
<tr><td>Um olho apagado</td><td>Cabo de 4 fios do olho (SDA/SCL invertidos é o mais comum).</td></tr>
<tr><td>ESP32 reinicia quando os servos mexem</td><td>MT3608 em 5,1 V, capacitor de 1000 µF soldado, bateria carregada.</td></tr>
<tr><td>Servo treme parado</td><td>Normal por 0,3 s; o firmware desliga o servo depois disso.</td></tr>
<tr><td>Toque não responde</td><td>Fio da fita de cobre; a fita precisa ter pelo menos 3 × 2 cm.</td></tr></table>""")

doc = f'<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>Monstrinho - manual v{E(VERSION)}</title><style>{CSS}</style></head><body>{"".join(pages)}</body></html>'
out = os.path.join(MAN, f"manual-v{VERSION}.html")
open(out, "w").write(doc)
print("html", out, pn[0], "paginas")

if "--pdf" in sys.argv:
    js = f"""const {{ chromium }} = require('playwright');
(async () => {{ const b = await chromium.launch(); const p = await b.newPage();
 await p.goto('file://{out}', {{waitUntil:'load'}});
 await p.pdf({{path:'{out[:-5]}.pdf', format:'A4', printBackground:true, preferCSSPageSize:true}}); await b.close(); }})();"""
    open("/tmp/_pdf.js", "w").write(js)
    npm = subprocess.run(["npm", "root", "-g"], capture_output=True, text=True).stdout.strip()
    subprocess.run(["node", "/tmp/_pdf.js"], check=True, env={**os.environ, "NODE_PATH": npm})
    print("pdf", out[:-5] + ".pdf")
