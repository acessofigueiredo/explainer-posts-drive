# Estrutura de Pastas no Google Drive

## Caminho Oficial de Destino

```text
Meu Drive
└── 04 - Projetos                    (ID: 1g2I-zcDhUs8ypK5Wx04-1XVbH0XpZF5J)
    └── Pasta de Despejo             (ID: 1YrCCBMaDlGTuyVYD3XRgRz7Dr3r1VzW1)
        └── Posts                    (ID: 1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE)
            └── YYYY-MM-DD - <Título do Tema>/
                ├── 01_narracao/
                ├── 02_roteiro_storyboard/
                ├── 03_video_final/
                └── 04_projeto_remotion/
```

URL direta da pasta raiz `Posts`:
https://drive.google.com/drive/folders/1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE

## Convenção de Nomes

- **Pasta do pedido**: `YYYY-MM-DD - <Título do Tema>`
  - Data no fuso horário `America/Sao_Paulo` (ex.: `2026-12-26`).
  - Exemplo: `2026-12-26 - Como Funciona o DNS`
  - Caracteres proibidos em nomes de pasta (`/ \ : * ? " < > |`) são substituídos por espaço e normalizados automaticamente por `publish-to-drive.sh`.
- **Arquivo de vídeo final**: `<slug-do-tema>.mp4` (ex.: `como-funciona-o-dns.mp4`).

## Resolução Automática e Variável de Ambiente

O script `scripts/publish-to-drive.sh` usa por padrão o ID `1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE`.
Caso a pasta seja movida ou você queira apontar para outra pasta raiz temporariamente:
- Defina `EXPLAINER_POSTS_DRIVE_FOLDER_ID=<NOVO_ID>`, ou
- Se o ID padrão não responder, o script automaticamente busca a hierarquia `04 - Projetos` → `Pasta de Despejo` → `Posts` via `gdrive readonly search`.

## Atualizações e Revisões

Se o usuário pedir ajustes no mesmo vídeo (mesma data e mesmo título), o script detecta a pasta e os arquivos existentes e usa `gdrive mutate update`, preservando os IDs, links e histórico de revisões do Google Drive sem criar cópias duplicadas.
