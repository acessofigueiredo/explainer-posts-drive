# Guia Visual Oficial: Formato 9:16 + Estilo Rubber Hose (Anos 1930)

Este documento define o padrão visual obrigatório do plugin `explainer-posts-drive`
para vídeos verticais narrados em estilo **Rubber Hose** (animação clássica dos anos 1930 —
Fleischer Studios, primeiros cartoons, Cuphead).

---

## 1. Contrato de Formato 9:16 (Vertical)

- **Resolução:** `1080x1920` (`width: 1080`, `height: 1920`)
- **Frame rate:** `30 fps` (para estética de cartoon clássico desenhado à mão, animar poses principais "on twos", ou seja, atualizando `Math.floor(frame / 2)` para o wobble de contorno e poses secundárias, mantendo câmera/legendas fluidas a 30 fps)
- **Codec:** H.264 (`libx264`, `yuv420p`) + áudio AAC 48 kHz
- **Validação obrigatória:**
  ```bash
  ./scripts/probe-mp4.sh out/<slug>.mp4 1080x1920 30
  ```

### Áreas Seguras (Safe Zones — Reels / Shorts / TikTok)

| Zona | Coordenadas (`1080x1920`) | Uso |
|---|---|---|
| Margem superior | `y: 0..220` | Livre de texto crítico (UI de topo das plataformas) |
| Margem inferior | `y: 1580..1920` | Livre de elementos essenciais (descrição/áudio/botões) |
| Margem direita | `x: 920..1080` (especialmente `y: 900..1600`) | Livre de ícones de curtir/comentar/compartilhar |
| **Palco principal (ação)** | `x: 80..960`, `y: 260..1280` | Personagem/objeto Rubber Hose preenchendo ~75–85% da largura |
| **Faixa de legendas** | `x: 90..940`, `y: 1320..1540` | Máximo 2 linhas, ≤ 28–32 caracteres/linha em 9:16, fonte bold com contorno |

---

## 2. Gramática Visual Rubber Hose

### Traço e Contorno (Ink)
- **Cor do traço:** nanquim quente `#1A1714` (nunca `#000000` puro digital).
- **Espessura:** traços principais grossos e uniformes (`strokeWidth: 7..10` no viewBox `1080x1920`), detalhes internos mais finos (`strokeWidth: 4..5`), sempre com `strokeLinecap="round"` e `strokeLinejoin="round"`.
- **Line boil (tremor orgânico de papel):** troque uma `seed` determinística a cada 2 ou 3 frames (`const boilStep = Math.floor(frame / 3)`) em um deslocamento leve de controle SVG ou `feTurbulence` (`baseFrequency="0.015"`, `numOctaves="2"`, `scale="2.2"`). **Nunca use `Math.random()`** — use funções puras de `frame`.

### Anatomia & Objetos Antropomorfizados
- **Membros "mangueira de borracha":** braços e pernas desenhados como curvas Bézier contínuas (`M ... Q ...` ou `C ...`), **sem cotovelos ou joelhos angulosos**, dobrando suavemente em arcos elásticos.
- **Mãos e pés:** luvas brancas (`#FBF7EC`) com 4 dedos arredondados e 3 risquinhos pretos nas costas da luva; sapatos grandes e arredondados estilo cartoon vintage.
- **Olhos pie-cut (fatia de pizza):** ovais altos preenchidos de `#1A1714` com um recorte triangular (`pie-cut`) em branco/creme no canto superior.
- **Objetos ganham vida:** servidores, moedas, relógios, celulares, lâmpadas, pastas e gráficos podem ter olhos pie-cut, braços rubber hose e expressões faciais para ilustrar conceitos abstratos da narração sem virar slide corporativo.

### Paleta Vintage (Papel & Tinta)
Escolha 1 fundo claro de papel envelhecido + 1 a 2 cores de destaque retrô por vídeo (nunca fundo navy/preto com neon/glow):

| Papel / Função | Hex sugerido | Uso |
|---|---|---|
| Fundo papel creme (padrão) | `#F4ECD8` | Fundo principal com vinheta suave `#E6D8B8` |
| Nanquim principal | `#1A1714` | Contornos, olhos pie-cut, sombras sólidas, texto |
| Branco luva / destaque | `#FFFDF5` | Luvas, brilho nos olhos, balões/placas |
| Vermelho cartão vintage | `#C84337` | Alerta, problema, ênfase principal |
| Azul petróleo retrô | `#2F5D73` | Mecanismo, tecnologia, solução |
| Mostarda ocre | `#D99B26` | Energia, destaque secundário, payoff |
| Verde sálvia retrô | `#4A7C59` | Sucesso, validação, resultado positivo |

### Textura de Película / Papel (Leve e Determinística)
- Vinheta radial suave nas bordas (`radial-gradient` de transparente para `rgba(26, 23, 20, 0.16)`).
- Grão sutil animado de forma determinística por `frame` (opacidade `0.04..0.06`) e ocasionais risquinhos verticais muito discretos para sensação de celulóide 1930, sem prejudicar a nitidez do texto.

---

## 3. Movimento Rubber Hose em Remotion

- **Idle bounce (balanço contínuo):** personagens e objetos vivos mantêm um leve bounce rítmico (~120 BPM = 1 ciclo a cada 15 frames a 30 fps):
  ```ts
  const bounce = Math.sin((frame / 15) * Math.PI * 2);
  const scaleY = 1 + bounce * 0.04;
  const scaleX = 1 - bounce * 0.03; // preserva volume (squash & stretch)
  ```
- **Entradas elásticas:** use `spring({ frame, fps, config: { damping: 10, stiffness: 160, mass: 0.7 } })` com leve overshoot e *squash & stretch* no pouso.
- **Um único palco contínuo:** em vez de cortar para "slides" desconectados, faça o personagem/objeto principal se transformar, puxar placas de título com a mão enluvada, abrir engrenagens internas ou deslizar o cenário por trás.
- **Tipografia retrô em cena:** títulos curtos (≤ 4–6 palavras) em estilo cartaz/intertítulo vintage (ex.: fontes display condensadas ou serifadas retrô com contorno `#1A1714` e sombra deslocada sólida `4px 4px 0 #1A1714`, sem blur/glow).

---

## 4. Checklist Específico 9:16 + Rubber Hose

Antes de renderizar o MP4 final, verifique no `contact-sheet.png`:
1. Aspecto é `1080x1920` (vertical 9:16) com todos os textos e legendas dentro das safe zones.
2. O assunto principal ocupa ~75–85% da largura do palco (sem espaços vazios excessivos no topo/base).
3. Estética Rubber Hose autêntica: fundo papel vintage, traço nanquim espesso arredondado, curvas elásticas sem juntas rígidas, olhos pie-cut/luvas quando aplicável, zero neon/glow.
4. Legendas sincronizadas com a narração, ≤ 2 linhas, ≤ 32 caracteres por linha, alto contraste.
