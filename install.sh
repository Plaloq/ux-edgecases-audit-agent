#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR=""
INSTALL_BROWSER=1
INSTALL_PROMPT=1
DRY_RUN=0

usage() {
  cat <<'EOF'
Uso: ./install.sh --target /ruta/al/proyecto [opciones]

Opciones:
  --target <ruta>   Ruta del repositorio destino (obligatorio)
  --no-browser      No copiar browser-testing-with-devtools
  --no-prompt       No enlazar prompts/audit.md en ~/.codex/prompts/
  --dry-run         Muestra qué se haría sin modificar archivos
  -h, --help        Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET_DIR="${2:-}"
      shift 2
      ;;
    --no-browser)
      INSTALL_BROWSER=0
      shift
      ;;
    --no-prompt)
      INSTALL_PROMPT=0
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Opción desconocida: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$TARGET_DIR" ]]; then
  echo "Error: falta --target /ruta/al/proyecto" >&2
  usage
  exit 1
fi

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: el directorio destino no existe: $TARGET_DIR" >&2
  exit 1
fi

TARGET_SKILLS="$TARGET_DIR/.agents/skills"
SRC_AUDITOR="$SCRIPT_DIR/.agents/skills/ux-edge-case-auditor"
SRC_BROWSER="$SCRIPT_DIR/.agents/skills/browser-testing-with-devtools"
SRC_PROMPT="$SCRIPT_DIR/prompts/audit.md"

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

echo "Instalando ux-edge-case-auditor en: $TARGET_SKILLS"
run_cmd mkdir -p "$TARGET_SKILLS"

# Reemplaza solo las carpetas propias del agente; conserva openspec-* u otras skills.
run_cmd rm -rf "$TARGET_SKILLS/ux-edge-case-auditor"
run_cmd cp -R "$SRC_AUDITOR" "$TARGET_SKILLS/"

if [[ "$INSTALL_BROWSER" -eq 1 && -d "$SRC_BROWSER" ]]; then
  echo "Instalando browser-testing-with-devtools en: $TARGET_SKILLS"
  run_cmd rm -rf "$TARGET_SKILLS/browser-testing-with-devtools"
  run_cmd cp -R "$SRC_BROWSER" "$TARGET_SKILLS/"
fi

if [[ "$INSTALL_PROMPT" -eq 1 && -f "$SRC_PROMPT" ]]; then
  CODEX_PROMPTS_DIR="${HOME}/.codex/prompts"
  echo "Enlazando comando /audit en: $CODEX_PROMPTS_DIR/audit.md"
  run_cmd mkdir -p "$CODEX_PROMPTS_DIR"
  run_cmd ln -sfn "$SRC_PROMPT" "$CODEX_PROMPTS_DIR/audit.md"
fi

echo "Listo."