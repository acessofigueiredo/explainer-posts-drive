# Explainer Video Posts (Drive) — Plugin para Antigravity

Plugin personalizado para o **Google Antigravity** que transforma **narrações enviadas por você** (áudio ou texto) em **vídeos explicativos animados** usando as skills de [`iart-ai/explainer-video-skills`](https://github.com/iart-ai/explainer-video-skills) e salva automaticamente cada pedido no seu **Google Drive** em:

```text
04 - Projetos/Pasta de Despejo/Posts/<YYYY-MM-DD> - <Título do Tema>/
├── 01_narracao/            # Áudio original, transcrição e legendas (.srt / .vtt)
├── 02_roteiro_storyboard/  # Storyboard cena a cena + timings.json
├── 03_video_final/         # Vídeo .mp4 validado + contact-sheet.png (+ .gif opcional)
└── 04_projeto_remotion/    # Projeto Remotion compactado (.tar.gz sem node_modules)
```

Pasta raiz configurada: [`Posts`](https://drive.google.com/drive/folders/1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE) (`1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE`).

---

## O que vem incluído

- **Regra sempre ativa (`rules/AGENTS.md`)**: garante a organização no Google Drive por `YYYY-MM-DD - <Título do Tema>`, a verificação visual antes do envio e o uso das skills de vídeo.
- **Agente dedicado (`agents/explainer-video-producer.md`)**: pode ser escolhido diretamente no Antigravity App ou via `agy --agent explainer-video-producer`.
- **7 Skills integradas (`skills/`)**:
  - `narrated-explainer-drive` — orquestrador principal (narração → timing → produção → verificação → upload no Drive).
  - `explainer-video` — explicadores narrados de 30–90s (script → storyboard → Remotion → legendas).
  - `whiteboard-animation` — animações estilo quadro branco / mão desenhando (`VideoScribe`).
  - `diagram-animation` — diagramas, fluxogramas e gráficos revelados passo a passo.
  - `isometric-animation` — cenas isométricas 2.5D e diagramas explodidos.
  - `wrapped-video` — vídeos verticais 9:16 orientados a dados / estatísticas.
  - `repo-launch-video` — vídeos curtos de lançamento/demo de projetos de software.
- **Scripts determinísticos (`scripts/`)**:
  - `analyze-narration.sh` — mede duração real (`ffprobe`) ou estimada (texto PT-BR) e frames a 30 fps.
  - `contact-sheet.sh` — gera mosaico de stills para inspeção visual.
  - `probe-mp4.sh` — valida resolução, codec, fps e duração do `.mp4`.
  - `seek-shot.sh` — captura frames de animações HTML (`?t=N`).
  - `publish-to-drive.sh` — cria/reutiliza `YYYY-MM-DD - <Título do Tema>` em `Posts` e envia/atualiza os arquivos via CLI `gdrive`.

---

## Pré-requisitos

1. **Plugin oficial do Google Drive (`gdrive`) conectado** no Antigravity (para autenticação automática no Drive).
2. **Node.js 20+** (para Remotion), **`ffmpeg` / `ffprobe`** (para análise de áudio, mosaico de frames e renderização) e **`jq`** (para o script de upload).

---

## Como instalar

### 1. Antigravity CLI (`agy`)

A partir de uma pasta local:
```bash
agy plugin install ./explainer-posts-drive
agy plugin validate --strict ./explainer-posts-drive
```

Ou a partir de um repositório GitHub (após subir este plugin para o seu GitHub):
```bash
agy plugin install https://github.com/<seu-usuario>/<seu-repo>
```

### 2. Antigravity App / Antigravity IDE (instalação manual)

- **Global (todos os projetos)**: copie a pasta `explainer-posts-drive` para:
  ```text
  ~/.gemini/config/plugins/explainer-posts-drive
  ```
- **Apenas no workspace atual**: copie a pasta `explainer-posts-drive` para:
  ```text
  .agents/plugins/explainer-posts-drive
  ```

---

## Como usar no dia a dia

1. Envie o arquivo de narração (`.mp3`, `.wav`, `.m4a`, `.ogg`, link do Drive ou o texto da narração) no chat do Antigravity.
2. Informe o **tema** (e, se quiser, o estilo: *explainer padrão*, *whiteboard*, *diagrama animado*, *isométrico*, *vertical 9:16* ou *horizontal 16:9*).
3. Exemplo de prompt:
   > "Crie um vídeo explicativo estilo whiteboard com esta narração sobre **Como funciona o cache em APIs** e salve no Drive."
4. O agente vai analisar a narração, criar o storyboard, construir e validar o vídeo em Remotion e salvar tudo em:
   `04 - Projetos/Pasta de Despejo/Posts/2026-12-26 - Como funciona o cache em APIs/`
