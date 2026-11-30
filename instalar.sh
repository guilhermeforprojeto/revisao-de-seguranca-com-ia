#!/usr/bin/env bash
# Instala a skill /revisao-seguranca no Claude Code (para todos os projetos).
# Uso: bash instalar.sh            -> ~/.claude/skills/revisao-seguranca
#      bash instalar.sh --projeto  -> ./.claude/skills/revisao-seguranca (só este projeto)
set -euo pipefail

ORIGEM="$(cd "$(dirname "$0")" && pwd)/skills/revisao-seguranca"
if [[ "${1:-}" == "--projeto" ]]; then
  DESTINO="./.claude/skills/revisao-seguranca"
else
  DESTINO="$HOME/.claude/skills/revisao-seguranca"
fi

[[ -f "$ORIGEM/SKILL.md" ]] || { echo "❌ Não achei skills/revisao-seguranca/SKILL.md. Rode a partir do repositório clonado."; exit 1; }

mkdir -p "$DESTINO"
cp "$ORIGEM/SKILL.md" "$DESTINO/SKILL.md"
echo "✅ Skill instalada em $DESTINO"
echo "   Abra o Claude Code no seu projeto e digite: /revisao-seguranca"
