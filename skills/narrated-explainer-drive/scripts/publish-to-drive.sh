#!/usr/bin/env bash
# publish-to-drive.sh — Organiza e envia os arquivos de um vídeo explicativo
# para a pasta do Google Drive: 04 - Projetos/Pasta de Despejo/Posts/<YYYY-MM-DD> - <Título do Tema>
#
# Requer: gdrive (autenticado), jq
#
# Uso:
#   scripts/publish-to-drive.sh --title "Como Funciona o DNS" --source-dir ./entrega
#   scripts/publish-to-drive.sh --title "Como Funciona o DNS" --date 2026-12-26 --source-dir ./entrega
#   scripts/publish-to-drive.sh --title "Teste" --source-dir ./entrega --dry-run
set -euo pipefail

DEFAULT_POSTS_FOLDER_ID="${EXPLAINER_POSTS_DRIVE_FOLDER_ID:-1p7-NjK31eTTIxHPG1VQwVeGdxHHY3UgE}"
TITLE=""
DATE_STR=""
SOURCE_DIR=""
DRY_RUN=0

usage() {
  cat <<'EOF'
Uso:
  publish-to-drive.sh --title "<Título do Tema>" --source-dir <diretório> [--date YYYY-MM-DD] [--dry-run]

Opções:
  --title       Título do tema do vídeo (obrigatório).
  --source-dir  Diretório local contendo os arquivos/subpastas a enviar (obrigatório).
  --date        Data no formato YYYY-MM-DD (padrão: hoje em America/Sao_Paulo).
  --dry-run     Valida autenticação e mostra o plano de envio sem modificar o Google Drive.
  -h, --help    Mostra esta ajuda.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --title)      TITLE="${2:-}"; shift 2 ;;
    --date)       DATE_STR="${2:-}"; shift 2 ;;
    --source-dir) SOURCE_DIR="${2:-}"; shift 2 ;;
    --dry-run)    DRY_RUN=1; shift ;;
    -h|--help)    usage; exit 0 ;;
    *)            echo "Erro: argumento desconhecido: $1" >&2; usage >&2; exit 1 ;;
  esac
done

[[ -n "$TITLE" ]] || { echo "Erro: --title é obrigatório." >&2; usage >&2; exit 1; }
[[ -n "$SOURCE_DIR" ]] || { echo "Erro: --source-dir é obrigatório." >&2; usage >&2; exit 1; }
[[ -d "$SOURCE_DIR" ]] || { echo "Erro: diretório não encontrado: $SOURCE_DIR" >&2; exit 1; }

command -v gdrive >/dev/null 2>&1 || { echo "Erro: CLI 'gdrive' não encontrada no PATH." >&2; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "Erro: 'jq' não encontrado no PATH." >&2; exit 1; }

if [[ -z "$DATE_STR" ]]; then
  DATE_STR="$(TZ="America/Sao_Paulo" date +%Y-%m-%d)"
fi

if ! [[ "$DATE_STR" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  echo "Erro: --date deve estar no formato YYYY-MM-DD (recebido: $DATE_STR)" >&2
  exit 1
fi

# Sanitiza título para nome limpo de pasta no Drive
CLEAN_TITLE="$(printf '%s' "$TITLE" | tr '/\\:*?"<>|' ' ' | sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//')"
[[ -n "$CLEAN_TITLE" ]] || { echo "Erro: título inválido após sanitização." >&2; exit 1; }
TARGET_FOLDER_NAME="${DATE_STR} - ${CLEAN_TITLE}"

# Verifica autenticação no Drive
if ! gdrive auth status >/dev/null 2>&1; then
  echo "Erro: CLI gdrive não está autenticada. Verifique a conexão do plugin Google Drive." >&2
  exit 1
fi

# Resolve a pasta raiz "04 - Projetos/Pasta de Despejo/Posts"
resolve_posts_folder_id() {
  if [[ -n "$DEFAULT_POSTS_FOLDER_ID" ]]; then
    if gdrive readonly info "$DEFAULT_POSTS_FOLDER_ID" --json >/dev/null 2>&1; then
      printf '%s' "$DEFAULT_POSTS_FOLDER_ID"
      return 0
    fi
  fi

  local p1 p2 p3
  p1="$(gdrive readonly search --name-exact "04 - Projetos" --type folder --json | jq -r '.[0].id // empty')"
  [[ -n "$p1" ]] || { echo "Erro: pasta '04 - Projetos' não encontrada no Drive." >&2; return 1; }

  p2="$(gdrive readonly search --parent-id "$p1" --name-exact "Pasta de Despejo" --type folder --json | jq -r '.[0].id // empty')"
  [[ -n "$p2" ]] || { echo "Erro: pasta 'Pasta de Despejo' não encontrada em '04 - Projetos'." >&2; return 1; }

  p3="$(gdrive readonly search --parent-id "$p2" --name-exact "Posts" --type folder --json | jq -r '.[0].id // empty')"
  [[ -n "$p3" ]] || { echo "Erro: pasta 'Posts' não encontrada em '04 - Projetos/Pasta de Despejo'." >&2; return 1; }

  printf '%s' "$p3"
}

POSTS_FOLDER_ID="$(resolve_posts_folder_id)"

ensure_folder() {
  local parent_id="$1"
  local folder_name="$2"
  local existing_id
  existing_id="$(gdrive readonly search --parent-id "$parent_id" --name-exact "$folder_name" --type folder --json | jq -r '.[0].id // empty')"
  if [[ -n "$existing_id" ]]; then
    printf '%s' "$existing_id"
  else
    gdrive mutate mkdir "$folder_name" --parent "$parent_id" --json | jq -r '.id'
  fi
}

upload_or_update_file() {
  local parent_id="$1"
  local file_path="$2"
  local base_name
  base_name="$(basename "$file_path")"

  local existing_id
  existing_id="$(gdrive readonly search --parent-id "$parent_id" --name-exact "$base_name" --json | jq -r '[.[] | select(.mimeType != "application/vnd.google-apps.folder")][0].id // empty')"

  if [[ -n "$existing_id" ]]; then
    gdrive mutate update "$existing_id" "$file_path" --json >/dev/null
    echo "  ↻ atualizado: $base_name"
  else
    gdrive mutate upload "$file_path" --parent "$parent_id" --json >/dev/null
    echo "  ↑ enviado:    $base_name"
  fi
}

sync_dir() {
  local local_dir="$1"
  local remote_parent_id="$2"

  local entry name sub_id
  shopt -s nullglob
  for entry in "$local_dir"/*; do
    name="$(basename "$entry")"
    if [[ "$name" == "node_modules" || "$name" == ".git" || "$name" == ".DS_Store" ]]; then
      continue
    fi
    if [[ -d "$entry" ]]; then
      echo "📁 Subpasta: $name"
      sub_id="$(ensure_folder "$remote_parent_id" "$name")"
      sync_dir "$entry" "$sub_id"
    elif [[ -f "$entry" ]]; then
      upload_or_update_file "$remote_parent_id" "$entry"
    fi
  done
  shopt -u nullglob
}

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[DRY-RUN] Pasta raiz Posts confirmada (ID: $POSTS_FOLDER_ID)"
  echo "[DRY-RUN] Destino: 04 - Projetos/Pasta de Despejo/Posts/${TARGET_FOLDER_NAME}"
  echo "[DRY-RUN] Arquivos a enviar de '$SOURCE_DIR':"
  find "$SOURCE_DIR" -maxdepth 3 -not -path '*/node_modules*' -not -path '*/.git*' -type f | sort | sed 's/^/  - /'
  exit 0
fi

echo "📂 Criando/localizando pasta: 04 - Projetos/Pasta de Despejo/Posts/${TARGET_FOLDER_NAME}"
PROJECT_FOLDER_ID="$(ensure_folder "$POSTS_FOLDER_ID" "$TARGET_FOLDER_NAME")"

sync_dir "$SOURCE_DIR" "$PROJECT_FOLDER_ID"

FOLDER_URL="https://drive.google.com/drive/folders/${PROJECT_FOLDER_ID}"
echo ""
echo "✓ Publicação concluída no Google Drive!"
echo "  Pasta: ${TARGET_FOLDER_NAME}"
echo "  ID:    ${PROJECT_FOLDER_ID}"
echo "  Link:  ${FOLDER_URL}"
