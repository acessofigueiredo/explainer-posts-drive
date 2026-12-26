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

3. **Qualidade visual e verificação antes do upload**:
   - Nunca entregue "apresentação de slides" genérica (fundo azul-escuro com glow neon e texto solto). Mantenha um palco visual contínuo, assunto preenchendo o quadro e legendas sincronizadas (≤ 2 linhas, ≤ 42 caracteres/linha).
   - Sempre gere stills de revisão (`contact-sheet.png`), inspecione visualmente e valide o `.mp4` com `probe-mp4.sh` antes de subir para o Drive.

4. **Organização dos entregáveis na subpasta do pedido**:
   - `01_narracao/` — áudio original, transcrição e legendas (`.srt` e `.vtt`).
   - `02_roteiro_storyboard/` — roteiro visual com timecodes e `timings.json`.
   - `03_video_final/` — vídeo `.mp4` final, `contact-sheet.png` e prévia opcional `.gif`.
   - `04_projeto_remotion/` — código-fonte compactado (`projeto-remotion.tar.gz`, sem `node_modules`).
