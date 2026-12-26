---
name: narrated-explainer-drive
description: >-
  Orquestra a criação de vídeos explicativos verticais (9:16, 1080x1920) em
  estilo desenho Rubber Hose (anos 1930) a partir de narrações (áudio ou texto)
  usando as skills de iart-ai/explainer-video-skills e salva automaticamente cada
  pedido no Google Drive em "04 - Projetos/Pasta de Despejo/Posts/<YYYY-MM-DD> -
  <Título do Tema>". Use sempre que o usuário enviar uma narração (arquivo de
  áudio ou roteiro) ou pedir para criar e salvar um vídeo explicativo na pasta
  de Posts do Drive.
---

# Narrated Explainer Video (9:16 · Rubber Hose) → Google Drive (`Posts`)

Workflow ponta a ponta para transformar uma **narração enviada pelo usuário**
(áudio ou texto) em um **vídeo explicativo vertical 9:16 (`1080x1920`)** com
**traços de desenho Rubber Hose (anos 1930)** usando Remotion +
`explainer-video-skills`, e organizar toda a entrega automaticamente no Google
Drive em:

```text
04 - Projetos/Pasta de Despejo/Posts/<YYYY-MM-DD> - <Título do Tema>/
```

- ID verificado da pasta raiz `Posts`: `1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE`
  (detalhes em [references/drive-structure.md](./references/drive-structure.md)).
- Guia visual obrigatório (safe zones 9:16, paleta vintage, traço nanquim,
  membros em curva Bézier, olhos pie-cut, luvas brancas, line boil e bounce):
  [references/rubber-hose-9x16.md](./references/rubber-hose-9x16.md).

---

## 1. Receber e analisar a narração

O usuário pode enviar:
- **Áudio de narração** (`.mp3`, `.wav`, `.m4a`, `.ogg`, `.aac`, `.flac` — anexado no chat ou via link do Google Drive).
- **Texto de narração** (roteiro colado no chat ou arquivo `.txt`/`.md`/Google Doc).
- **Tema + variações desejadas** (se o título do tema não vier explícito, gere um título curto e claro em português a partir da narração).

### Passos obrigatórios de entrada
1. Se a narração veio via link do Google Drive, baixe o arquivo localmente com `gdrive readonly download <FILE_ID> --out <destino>`.
2. Execute o analisador de duração/frames:
   ```bash
   ./scripts/analyze-narration.sh <arquivo_narracao> 30
   ```
3. Se for **áudio sem transcrição**, obtenha a transcrição com timestamps precisos (por exemplo via `gemini-api` / Whisper / transcrição fornecida pelo usuário) para travar os tempos reais de cada frase (`startSec`, `endSec`) antes de montar o storyboard.
4. **Formato e estilo padrão obrigatórios** (a menos que o usuário peça explicitamente outro):
   - **Proporção:** Vertical **9:16 (`1080x1920` @ `30 fps`)**, respeitando as safe zones de Reels / Shorts / TikTok (`y: 260..1280` palco principal; `y: 1320..1540` legendas).
   - **Estética visual:** **Rubber Hose (anos 1930)** — leia e siga integralmente [references/rubber-hose-9x16.md](./references/rubber-hose-9x16.md) (fundo papel vintage `#F4ECD8`, contorno nanquim `#1A1714` grosso e arredondado, braços/pernas em curvas Bézier elásticas sem juntas rígidas, olhos *pie-cut*, luvas brancas, objetos antropomorfizados, *idle bounce* rítmico e *line boil* determinístico por frame).

---

## 2. Escolher a skill visual certa (`explainer-video-skills`)

Carregue e siga **obrigatoriamente** `explainer-video` (estrutura narrativa, ritmo, sincronia de VO e legendas) combinada com a estética **Rubber Hose 9:16** ([references/rubber-hose-9x16.md](./references/rubber-hose-9x16.md)), somando outra skill do pacote `iart-ai/explainer-video-skills` quando o conteúdo pedir:

| Situação / Pedido do Usuário | Skill a ativar (sempre em 9:16 + Rubber Hose) |
|---|---|
| Vídeo explicativo narrado geral (conceito, produto, processo, 30–90s) | `explainer-video` (padrão) |
| Desenho traço a traço / mão desenhando no papel (`VideoScribe`) | `whiteboard-animation` + `explainer-video` |
| Arquitetura, fluxograma, gráfico animado, números crescendo | `diagram-animation` + `explainer-video` |
| Cena 2.5D isométrica, camadas empilhadas, visão explodida | `isometric-animation` + `explainer-video` |
| Retrospectiva / dados / estatísticas em vídeo vertical 9:16 | `wrapped-video` |
| Vídeo de lançamento/demo de um repositório ou projeto de software | `repo-launch-video` |

---

## 3. Produzir o vídeo (Script → Storyboard → Remotion 9:16 Rubber Hose → Legendas)

1. **Respeite a narração do usuário como espinha dorsal**: o áudio/texto do usuário guia todos os cortes (`EVENTS` em frames). Não altere a fala do usuário sem pedir confirmação.
2. **Crie o storyboard mapeado à narração** (`roteiro_storyboard.md` + `timings.json`): cada frase/bloco da narração mapeia para uma ação visual contínua no mesmo palco vertical 9:16 com estética Rubber Hose (personagem/objetos antropomorfizados interagindo com placas e mecanismos; nunca slides genéricos em fundo escuro com neon).
3. **Construa o projeto em Remotion (`1080x1920`, `30 fps`)**:
   - Toda animação orientada por `useCurrentFrame()` (sem `Date.now()`, `Math.random()` ou CSS transitions).
   - Aplique o visual Rubber Hose de [references/rubber-hose-9x16.md](./references/rubber-hose-9x16.md): traços SVG grossos `#1A1714`, curvas Bézier elásticas, *squash & stretch*, *idle bounce* e *line boil* determinístico.
   - Integre o áudio original com `<Audio src={staticFile("narracao.<ext>")} />`.
   - Gere legendas `.srt` e `.vtt` sincronizadas pelo mesmo array de tempos (`timings.json`) e queime legendas retrô de alto contraste dentro da safe zone vertical (`y: 1320..1540`, ≤ 2 linhas, ≤ 32 caracteres/linha).
4. **Loop de verificação obrigatório antes do encode final**:
   - Verifique que `ffmpeg` / `ffprobe` e dependências Remotion estão instaladas.
   - Renderize stills em momentos-chave (mínimo 8 frames distribuídos pelos blocos com `npx remotion still`).
   - Monte o painel de revisão com:
     ```bash
     ./scripts/contact-sheet.sh out/contact-sheet.png out/f-*.png
     ```
   - Inspecione `out/contact-sheet.png` visualmente: confira o enquadramento 9:16, safe zones, autenticidade do traço Rubber Hose (sem neon/slides), ausência de texto cortado e alinhamento com a narração. Corrija e re-verifique antes de encodar.
   - Renderize o vídeo final com `npx remotion render` e valide o arquivo:
     ```bash
     ./scripts/probe-mp4.sh out/<slug>.mp4 1080x1920 30
     ```

---

## 4. Montar a pasta de entrega e publicar no Google Drive

Prepare um diretório local de entrega (ex.: `./entrega/`) com exatamente esta estrutura limpa:

```text
entrega/
├── 01_narracao/
│   ├── narracao.<ext>          # Áudio original enviado (se houver)
│   ├── narracao.txt            # Texto/transcrição completa
│   ├── legendas.srt            # Legendas sincronizadas (SRT)
│   └── legendas.vtt            # Legendas sincronizadas (VTT)
├── 02_roteiro_storyboard/
│   ├── roteiro_storyboard.md   # Roteiro visual cena a cena com timecodes
│   └── timings.json            # Array de eventos/frames usado no Remotion
├── 03_video_final/
│   ├── <slug>.mp4              # Vídeo final validado (H.264 + AAC)
│   ├── contact-sheet.png       # Mosaico de frames para revisão rápida
│   └── preview.gif             # Opcional: prévia curta em GIF
└── 04_projeto_remotion/
    └── projeto-remotion.tar.gz # Código-fonte do projeto Remotion (sem node_modules)
```

Empacote o código-fonte do projeto Remotion excluindo dependências pesadas:
```bash
tar --exclude='node_modules' --exclude='.git' --exclude='out' -czf entrega/04_projeto_remotion/projeto-remotion.tar.gz -C <pasta_projeto_remotion> .
```

Em seguida, valide com `--dry-run` e publique no Google Drive:
```bash
# Validação rápida (sem alterar o Drive)
./scripts/publish-to-drive.sh --title "<Título do Tema>" --source-dir ./entrega --dry-run

# Envio oficial para 04 - Projetos/Pasta de Despejo/Posts/<YYYY-MM-DD> - <Título do Tema>
./scripts/publish-to-drive.sh --title "<Título do Tema>" --source-dir ./entrega
```

- A data padrão usa o fuso `America/Sao_Paulo` (`YYYY-MM-DD`). Use `--date YYYY-MM-DD` se o usuário informar outra data.
- Reexecutar o comando com o mesmo `--date` e `--title` **atualiza os arquivos no lugar** (preservando IDs e links no Drive, sem duplicar arquivos).

---

## 5. Resposta final ao usuário

Ao concluir, informe de forma objetiva:
1. O link clicável da pasta criada no Google Drive (`https://drive.google.com/drive/folders/<ID>`).
2. O resumo técnico do vídeo (`resolução`, `fps`, `duração`, `codec`) confirmado pelo `probe-mp4.sh`.
3. A lista de arquivos salvos em cada subpasta (`01_narracao`, `02_roteiro_storyboard`, `03_video_final`, `04_projeto_remotion`).
4. Como ajustar qualquer cena ou re-renderizar rapidamente se o usuário quiser uma revisão.
