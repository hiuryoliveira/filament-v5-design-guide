#!/usr/bin/env bash
# Instala o Guia de Design Filament v5 num projeto Laravel/Filament.
# Uso: bash install.sh [pasta-do-projeto] [--claude] [--cursor] [--copilot] [--agents] [--all]
# Sem flags, instala tudo. Pode ser executado de novo para atualizar (os blocos marcados são substituídos).
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="."
TOOLS=()

for arg in "$@"; do
  case "$arg" in
    --claude|--cursor|--copilot|--agents) TOOLS+=("${arg#--}") ;;
    --all) TOOLS=(claude cursor copilot agents) ;;
    -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
    -*) echo "Opção desconhecida: $arg" >&2; exit 1 ;;
    *) TARGET="$arg" ;;
  esac
done
[ ${#TOOLS[@]} -eq 0 ] && TOOLS=(claude cursor copilot agents)

[ -d "$TARGET" ] || { echo "Pasta não encontrada: $TARGET" >&2; exit 1; }
TARGET="$(cd "$TARGET" && pwd)"
[ -f "$TARGET/artisan" ] || echo "Aviso: $TARGET não parece um projeto Laravel (sem artisan). Continuando mesmo assim."

# Substitui (ou acrescenta) o bloco entre os marcadores filament-v5-design:start/end
upsert_block() {
  local file="$1" snippet="$2"
  mkdir -p "$(dirname "$file")"
  touch "$file"
  local tmp; tmp="$(mktemp)"
  awk '/<!-- filament-v5-design:start -->/{skip=1} !skip{print} /<!-- filament-v5-design:end -->/{skip=0}' "$file" > "$tmp"
  local body; body="$(cat "$tmp")"   # $(...) já remove quebras de linha finais
  if [ -n "$body" ]; then printf '%s\n\n' "$body" > "$file"; else : > "$file"; fi
  cat "$snippet" >> "$file"
  rm -f "$tmp"
  echo "  atualizado: ${file#$TARGET/}"
}

echo "Instalando em $TARGET"

mkdir -p "$TARGET/docs/design/screenshots"
cp "$SRC/docs/guia-design-filament-v5.md" "$TARGET/docs/design/filament-v5.md"
cp "$SRC/docs/screenshots/"* "$TARGET/docs/design/screenshots/"
echo "  copiado: docs/design/filament-v5.md (+ screenshots)"

for tool in "${TOOLS[@]}"; do
  case "$tool" in
    claude)
      mkdir -p "$TARGET/.claude/skills"
      rm -rf "$TARGET/.claude/skills/filament-v5-design"
      cp -R "$SRC/ai/claude-code/skills/filament-v5-design" "$TARGET/.claude/skills/"
      echo "  copiado: .claude/skills/filament-v5-design/"
      upsert_block "$TARGET/CLAUDE.md" "$SRC/ai/claude-code/CLAUDE.md.snippet"
      ;;
    cursor)
      mkdir -p "$TARGET/.cursor/rules"
      cp "$SRC/ai/cursor/rules/filament-v5-design.mdc" "$TARGET/.cursor/rules/"
      echo "  copiado: .cursor/rules/filament-v5-design.mdc"
      ;;
    copilot)
      mkdir -p "$TARGET/.github/instructions"
      cp "$SRC/ai/copilot/instructions/filament-v5-design.instructions.md" "$TARGET/.github/instructions/"
      echo "  copiado: .github/instructions/filament-v5-design.instructions.md"
      ;;
    agents)
      upsert_block "$TARGET/AGENTS.md" "$SRC/ai/agents/AGENTS.md.snippet"
      ;;
  esac
done

echo "Pronto. Faça commit dos arquivos acima para que toda a equipe (e toda IA) use o guia."
