# Regras do Plugin Explainer Video Posts (Drive)

Sempre que o usuário pedir para criar, editar ou salvar um **vídeo explicativo** a partir de uma narração (áudio ou texto):

1. **Destino obrigatório no Google Drive**:
   - Pasta raiz: `04 - Projetos/Pasta de Despejo/Posts` (ID: `1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE`).
   - Cada pedido deve ficar em sua própria subpasta nomeada exatamente como:
     `YYYY-MM-DD - <Título do Tema>` (data no fuso `America/Sao_Paulo`).
   - Use o script `scripts/publish-to-drive.sh` (com `--dry-run` antes do envio quando útil) ou a CLI `gdrive` para criar a pasta e enviar os arquivos.
   - Nunca apague arquivos existentes no Drive sem pedido explícito do usuário; ao re-enviar o mesmo projeto, atualize arquivos existentes com `gdrive mutate update`.

2. **Uso obrigatório das skills de vídeo explicativo**:
   - Acione a skill orquestradora `narrated-explainer-drive` junto com a skill visual apropriada do pacote `explainer-video-skills` (`explainer-video`, `whiteboard-animation`, `diagram-animation`, `isometric-animation`, `wrapped-video` ou `repo-launch-video`).
   - Trate a narração fornecida pelo usuário como fonte de verdade do roteiro e dos tempos (`EVENTS` em frames).

3. **Formato 9:16 e estética Rubber Hose obrigatórios por padrão**:
   - **Proporção:** sempre gerar em **9:16 vertical (`1080x1920` @ `30 fps`)**, respeitando as safe zones de Reels / Shorts / TikTok (`y: 260..1280` palco principal; `y: 1320..1540` legendas), salvo se o usuário pedir outra proporção explicitamente.
   - **Traço Rubber Hose (anos 1930):** seguir `skills/narrated-explainer-drive/references/rubber-hose-9x16.md` — fundo papel vintage (`#F4ECD8`), contorno nanquim `#1A1714` espesso e arredondado, braços/pernas em curvas Bézier elásticas sem juntas rígidas, olhos *pie-cut*, luvas brancas, objetos antropomorfizados, *idle bounce* rítmico e *line boil* determinístico. Nunca usar estética genérica de slides escuros com neon/glow.
   - **Verificação antes do upload:** sempre gerar stills (`contact-sheet.png`), inspecionar visualmente e validar o `.mp4` com `probe-mp4.sh out/<slug>.mp4 1080x1920 30` antes de subir para o Drive.

4. **Organização dos entregáveis na subpasta do pedido**:
   - `01_narracao/` — áudio original, transcrição e legendas (`.srt` e `.vtt`).
   - `02_roteiro_storyboard/` — roteiro visual com timecodes e `timings.json`.
   - `03_video_final/` — vídeo `.mp4` final, `contact-sheet.png` e prévia opcional `.gif`.
   - `04_projeto_remotion/` — código-fonte compactado (`projeto-remotion.tar.gz`, sem `node_modules`).
