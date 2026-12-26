# `scripts/` — Toolkit de produção, verificação e publicação no Google Drive

Scripts determinísticos incluídos no plugin `explainer-posts-drive`:

| Script | Função |
|---|---|
| `analyze-narration.sh` | Calcula duração real (via `ffprobe`) ou estimada (texto em PT-BR), total de frames a 30 fps e orçamento por bloco narrativo. |
| `contact-sheet.sh` | Agrupa frames renderizados lado a lado (`start \| mid \| end \| ...`) em uma única imagem para inspeção visual antes do encode. |
| `probe-mp4.sh` | Lê e valida resolução, codec, fps e duração do `.mp4` renderizado. |
| `seek-shot.sh` | Captura frames congelados de animações HTML (`?t=N`) via Playwright. |
| `publish-to-drive.sh` | Cria/reutiliza `04 - Projetos/Pasta de Despejo/Posts/<YYYY-MM-DD> - <Título do Tema>` no Google Drive e envia ou atualiza todos os arquivos entregáveis. |

## Exemplos de uso

```bash
# 1. Analisar a narração recebida
scripts/analyze-narration.sh narracao.mp3 30

# 2. Verificar frames renderizados antes de encodar o vídeo final
scripts/contact-sheet.sh out/contact-sheet.png out/f-01.png out/f-02.png out/f-03.png

# 3. Validar o MP4 final
scripts/probe-mp4.sh out/video.mp4 1920x1080 30

# 4. Simular (dry-run) ou publicar a entrega completa no Google Drive
scripts/publish-to-drive.sh --title "Como Funciona o DNS" --source-dir ./entrega --dry-run
scripts/publish-to-drive.sh --title "Como Funciona o DNS" --source-dir ./entrega
```
